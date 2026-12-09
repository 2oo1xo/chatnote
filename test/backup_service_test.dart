import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:chatnote/core/app_storage.dart';
import 'package:chatnote/data/models/folder.dart';
import 'package:chatnote/data/models/folder_palette.dart';
import 'package:chatnote/data/models/note.dart';
import 'package:chatnote/data/repositories/folder_repository.dart';
import 'package:chatnote/data/repositories/note_repository.dart';
import 'package:chatnote/data/services/attachment_service.dart';
import 'package:chatnote/data/services/backup_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempRoot;
  final folders = FolderRepository();
  final notes = NoteRepository();
  final backup = BackupService();

  setUpAll(() async {
    tempRoot = await Directory.systemTemp.createTemp('chatnote_backup_test');
    AppStorage.documentsDir = Directory('${tempRoot.path}/Documents')..createSync();
    Hive.init('${tempRoot.path}/hive');
    await Hive.openBox(AppStorage.foldersBox);
    await Hive.openBox(AppStorage.notesBox);
  });

  tearDownAll(() async {
    await Hive.close();
    tempRoot.deleteSync(recursive: true);
  });

  /// Empties the database and the documents folder, like a fresh install.
  Future<void> wipe() async {
    await Hive.box(AppStorage.foldersBox).clear();
    await Hive.box(AppStorage.notesBox).clear();
    for (final entry in AppStorage.documentsDir.listSync()) {
      entry.deleteSync(recursive: true);
    }
  }

  setUp(wipe);

  /// Writes an attachment file the way the app does and returns its path.
  String attachment(String subdir, String name, String content) {
    // Voice recordings are saved straight into the documents folder.
    final dir = subdir.isEmpty ? AppStorage.documentsDir : AttachmentService.ensureDir(subdir);
    final file = File('${dir.path}/$name')..writeAsStringSync(content);
    return file.path;
  }

  Note note(String id, NoteType type, {String text = '', String? filePath, String? folderId}) => Note(
        id: id,
        type: type,
        text: text,
        filePath: filePath,
        durationMs: type == NoteType.voice ? 4200 : null,
        createdAt: DateTime(2026, 12, 9, 10, int.parse(id)),
        folderId: folderId,
      );

  /// Saves one of every kind of note in two folders.
  void seed() {
    folders.save(Folder(id: 'work', name: 'Work', icon: folderIcons[0], color: folderColors[5]));
    folders.save(Folder(id: 'idea', name: 'idea', icon: folderIcons[8], color: folderColors[20]));
    notes.save(note('1', NoteType.text, text: 'Hello', folderId: 'work'));
    notes.save(note('2', NoteType.text, text: 'Milk\nEggs').toChecklist().toggleItem(1));
    notes.save(note('3', NoteType.image, filePath: attachment('images', '3_photo.jpg', 'PHOTO'), folderId: 'idea'));
    notes.save(note('4', NoteType.file, text: 'report.pdf', filePath: attachment('files', '4_report.pdf', 'PDF')));
    notes.save(note('5', NoteType.voice, filePath: attachment('', 'voice_5.m4a', 'VOICE')));
  }

  /// Comparable summary of a note, without the machine-specific file path.
  Map<String, dynamic> summary(Note n) => n.toMap()
    ..remove('filePath')
    ..['file'] = n.filePath == null ? null : File(n.filePath!).readAsStringSync();

  test('restore brings back every folder, note and attachment', () async {
    seed();
    final foldersBefore = folders.getAll().map((f) => f.toMap()).toList();
    final notesBefore = notes.getAll().map(summary).toList();

    final zipPath = await backup.export();
    final zipBytes = File(zipPath).readAsBytesSync();
    await wipe();
    expect(notes.getAll(), isEmpty);

    final zip = File('${tempRoot.path}/backup.zip')..writeAsBytesSync(zipBytes);
    final result = await backup.import(zip.path);

    expect(result, (notes: 5, folders: 2));
    expect(folders.getAll().map((f) => f.toMap()).toList(), unorderedEquals(foldersBefore));
    expect(notes.getAll().map(summary).toList(), notesBefore);
  });

  test('checklist ticks and voice length survive', () async {
    seed();
    final zip = await backup.export();
    final bytes = File(zip).readAsBytesSync();
    await wipe();
    await backup.import((File('${tempRoot.path}/b.zip')..writeAsBytesSync(bytes)).path);

    final checklist = notes.getById('2')!;
    expect(checklist.type, NoteType.checklist);
    expect(checklist.items.map((i) => (i.text, i.done)), [('Milk', false), ('Eggs', true)]);
    expect(notes.getById('5')!.durationMs, 4200);
  });

  test('restored attachments live in the current documents folder', () async {
    seed();
    final zip = await backup.export();
    final bytes = File(zip).readAsBytesSync();
    await wipe();
    await backup.import((File('${tempRoot.path}/b.zip')..writeAsBytesSync(bytes)).path);

    for (final n in notes.getAll().where((n) => n.filePath != null)) {
      expect(n.filePath, startsWith(AppStorage.documentsDir.path));
      expect(File(n.filePath!).existsSync(), isTrue, reason: n.filePath);
    }
  });

  test('restoring the same backup twice does not duplicate anything', () async {
    seed();
    final zip = await backup.export();

    await backup.import(zip);
    await backup.import(zip);

    expect(folders.getAll(), hasLength(2));
    expect(notes.getAll(), hasLength(5));
  });

  test('restore keeps notes that are not in the backup', () async {
    seed();
    final zip = await backup.export();
    notes.save(note('9', NoteType.text, text: 'Written after the backup'));

    await backup.import(zip);

    expect(notes.getById('9')?.text, 'Written after the backup');
    expect(notes.getAll(), hasLength(6));
  });

  test('restore does not overwrite an existing file with the same name', () async {
    seed();
    final zip = await backup.export();
    final original = notes.getById('3')!.filePath!;

    await backup.import(zip);

    expect(File(original).readAsStringSync(), 'PHOTO');
    final restored = notes.getById('3')!.filePath!;
    expect(restored, isNot(original));
    expect(File(restored).readAsStringSync(), 'PHOTO');
  });

  test('a note whose attachment is missing from the zip loses only its file', () async {
    final manifest = utf8.encode(jsonEncode({
      'version': 1,
      'folders': [],
      'notes': [note('1', NoteType.image, filePath: 'images/gone.jpg').toMap()],
    }));
    final zipPath = '${tempRoot.path}/missing.zip';
    final encoder = ZipFileEncoder()..create(zipPath);
    encoder.addArchiveFile(ArchiveFile('backup.json', manifest.length, manifest));
    await encoder.close();

    await backup.import(zipPath);

    final restored = notes.getById('1')!;
    expect(restored.type, NoteType.image);
    expect(restored.filePath, isNull);
  });

  test('a zip without backup.json is rejected and changes nothing', () async {
    seed();
    final zipPath = '${tempRoot.path}/other.zip';
    final encoder = ZipFileEncoder()..create(zipPath);
    encoder.addArchiveFile(ArchiveFile('hello.txt', 2, utf8.encode('hi')));
    await encoder.close();

    await expectLater(backup.import(zipPath), throwsA(isA<FormatException>()));
    expect(notes.getAll(), hasLength(5));
  });

  test('a backup from a newer app version is rejected', () async {
    final manifest = utf8.encode(jsonEncode({'version': 99, 'folders': [], 'notes': []}));
    final zipPath = '${tempRoot.path}/newer.zip';
    final encoder = ZipFileEncoder()..create(zipPath);
    encoder.addArchiveFile(ArchiveFile('backup.json', manifest.length, manifest));
    await encoder.close();

    await expectLater(backup.import(zipPath), throwsA(isA<FormatException>()));
  });
}
