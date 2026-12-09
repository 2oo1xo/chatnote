import 'package:hive_flutter/hive_flutter.dart';

import '../../core/app_storage.dart';
import '../models/note.dart';
import '../services/attachment_service.dart';

class NoteRepository {
  Box get _box => Hive.box(AppStorage.notesBox);

  /// All notes, oldest first.
  List<Note> getAll() =>
      _box.values.map((m) => Note.fromMap(m as Map)).toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  Note? getById(String id) {
    final raw = _box.get(id);
    return raw == null ? null : Note.fromMap(raw);
  }

  void save(Note note) => _box.put(note.id, note.toMap());

  /// Deletes the note and its attachment file, if any.
  void delete(String id) {
    final note = getById(id);
    if (note?.filePath != null) AttachmentService.deleteFile(note!.filePath!);
    _box.delete(id);
  }

  /// Moves every note in [folderId] back to "All".
  void unfileAll(String folderId) {
    for (final note in getAll().where((n) => n.folderId == folderId)) {
      save(note.inFolder(null));
    }
  }
}
