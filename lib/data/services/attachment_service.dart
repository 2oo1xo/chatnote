import 'dart:io';

import '../../core/app_storage.dart';
import '../models/note.dart';

/// File-system helpers for note attachments.
class AttachmentService {
  AttachmentService._();

  /// The folder an attachment of [type] belongs in (used for imports and backups).
  static String subdirFor(NoteType type) => switch (type) {
        NoteType.image => 'images',
        NoteType.file => 'files',
        NoteType.voice => 'voice',
        NoteType.text || NoteType.checklist => 'misc',
      };

  static String fileNameOf(String path) => path.split(Platform.pathSeparator).last.split('/').last;

  static Directory ensureDir(String subdir) {
    final dir = Directory('${AppStorage.documentsDir.path}/$subdir');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  /// Copies [srcPath] into the app's [subdir]. Returns the new path, or null on failure.
  static Future<String?> importFile(String srcPath, String subdir) async {
    try {
      final dest = '${ensureDir(subdir).path}/${DateTime.now().millisecondsSinceEpoch}_${fileNameOf(srcPath)}';
      await File(srcPath).copy(dest);
      return dest;
    } catch (_) {
      return null;
    }
  }

  /// Where a new voice recording should be written.
  static String newVoiceRecordingPath() =>
      '${AppStorage.documentsDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

  static void deleteFile(String path) {
    try {
      final file = File(path);
      if (file.existsSync()) file.deleteSync();
    } catch (_) {}
  }
}
