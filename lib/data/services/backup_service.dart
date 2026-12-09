import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';

import '../../core/app_storage.dart';
import '../models/folder.dart';
import '../models/note.dart';
import '../repositories/folder_repository.dart';
import '../repositories/note_repository.dart';
import 'attachment_service.dart';

typedef RestoreResult = ({int notes, int folders});

/// Zip backups: `backup.json` (folders + notes) plus attachments stored as
/// `images/…`, `files/…` and `voice/…`.
class BackupService {
  BackupService({FolderRepository? folders, NoteRepository? notes})
      : _folders = folders ?? FolderRepository(),
        _notes = notes ?? NoteRepository();

  static const _formatVersion = 1;
  static const _manifestName = 'backup.json';

  final FolderRepository _folders;
  final NoteRepository _notes;

  // ── Export ────────────────────────────────────────────────

  /// Creates a backup zip and returns its path.
  Future<String> export() async {
    final notes = _notes.getAll();
    final manifest = utf8.encode(jsonEncode({
      'version': _formatVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'folders': _folders.getAll().map((f) => f.toMap()).toList(),
      'notes': notes.map(_toPortableMap).toList(),
    }));

    final zipPath = _newBackupPath();
    final encoder = ZipFileEncoder()..create(zipPath);
    encoder.addArchiveFile(ArchiveFile(_manifestName, manifest.length, manifest));

    for (final note in notes) {
      final path = note.filePath;
      if (path == null || !File(path).existsSync()) continue;
      await encoder.addFile(File(path), _archivePathFor(note));
    }

    await encoder.close();
    return zipPath;
  }

  /// Note map with its absolute file path replaced by the path inside the zip.
  Map<String, dynamic> _toPortableMap(Note note) {
    final map = note.toMap();
    if (note.filePath != null) map['filePath'] = _archivePathFor(note);
    return map;
  }

  String _archivePathFor(Note note) =>
      '${AttachmentService.subdirFor(note.type)}/${AttachmentService.fileNameOf(note.filePath!)}';

  String _newBackupPath() {
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
    final path = '${AppStorage.documentsDir.path}/notechat_backup_$timestamp.zip';
    AttachmentService.deleteFile(path);
    return path;
  }

  // ── Import ────────────────────────────────────────────────

  /// Merges a backup into current data. Items with the same id are overwritten;
  /// everything else is kept.
  Future<RestoreResult> import(String zipPath) async {
    final archive = ZipDecoder().decodeBytes(File(zipPath).readAsBytesSync());
    final data = _readManifest(archive);

    final folders = (data['folders'] as List).cast<Map>();
    for (final m in folders) {
      _folders.save(Folder.fromMap(m));
    }

    final notes = (data['notes'] as List).cast<Map>();
    for (final raw in notes) {
      final map = Map<String, dynamic>.from(raw);
      final relPath = map['filePath'] as String?;
      if (relPath != null) map['filePath'] = _extractAttachment(archive, relPath);
      _notes.save(Note.fromMap(map));
    }

    return (notes: notes.length, folders: folders.length);
  }

  Map<String, dynamic> _readManifest(Archive archive) {
    final entry = archive.findFile(_manifestName);
    if (entry == null) {
      throw const FormatException('Not a valid NoteChat backup (missing backup.json)');
    }
    final data = jsonDecode(utf8.decode(entry.content as List<int>)) as Map<String, dynamic>;

    final version = data['version'] as int? ?? 1;
    if (version > _formatVersion) {
      throw FormatException('Backup is from a newer version of the app ($version). Update the app first.');
    }
    return data;
  }

  /// Writes the attachment at [relPath] (e.g. `images/123_a.jpg`) into the app
  /// directory and returns its new absolute path. Returns null when the zip does
  /// not contain it, so the note shows a "broken" placeholder.
  String? _extractAttachment(Archive archive, String relPath) {
    final parts = relPath.split('/');
    if (parts.length != 2) return relPath;

    final entry = archive.findFile(relPath);
    if (entry == null) return null;

    final dir = AttachmentService.ensureDir(parts[0]);
    final dest = _uniquePath(dir, parts[1]);
    File(dest).writeAsBytesSync(entry.content as List<int>);
    return dest;
  }

  /// `dir/name`, or `dir/1_name`, `dir/2_name`… if taken.
  String _uniquePath(Directory dir, String name) {
    var candidate = name;
    for (var n = 1; File('${dir.path}/$candidate').existsSync(); n++) {
      candidate = '${n}_$name';
    }
    return '${dir.path}/$candidate';
  }
}
