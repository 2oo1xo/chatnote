import 'package:hive_flutter/hive_flutter.dart';

import '../../core/app_storage.dart';
import '../models/note.dart';
import '../services/attachment_service.dart';

/// Notes in Hive. Attachment paths are stored relative to the documents folder
/// and handed out as absolute paths, so they survive iOS container changes.
class NoteRepository {
  Box get _box => Hive.box(AppStorage.notesBox);

  /// All notes, oldest first.
  List<Note> getAll() =>
      _box.values.map(_fromStored).toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  Note? getById(String id) {
    final raw = _box.get(id);
    return raw == null ? null : _fromStored(raw);
  }

  void save(Note note) {
    final map = note.toMap();
    final path = note.filePath;
    if (path != null) map['filePath'] = AppStorage.toStoredPath(path);
    _box.put(note.id, map);
  }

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

  Note _fromStored(dynamic raw) {
    final map = Map<String, dynamic>.from(raw as Map);
    final path = map['filePath'] as String?;
    if (path != null) map['filePath'] = AppStorage.resolveStoredPath(path);
    return Note.fromMap(map);
  }
}
