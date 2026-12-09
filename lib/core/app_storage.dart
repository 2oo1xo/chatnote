import 'dart:io';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

/// Owns app-wide storage setup: the Hive boxes and the documents directory
/// where attachments live.
class AppStorage {
  AppStorage._();

  static const foldersBox = 'folders';
  static const notesBox = 'notes';
  static const metaBox = 'meta';

  static late final Directory documentsDir;

  static Future<void> init() async {
    await Hive.initFlutter();
    documentsDir = await getApplicationDocumentsDirectory();
    await Future.wait([
      Hive.openBox(foldersBox),
      Hive.openBox(notesBox),
      Hive.openBox(metaBox),
    ]);
  }

  static const _documentsMarker = '/Documents/';

  /// Path to save in the database: relative to [documentsDir] when the file
  /// lives inside it. iOS renames the app's container on every reinstall or
  /// update, so absolute paths go stale.
  static String toStoredPath(String absolutePath) {
    final prefix = '${documentsDir.path}/';
    return absolutePath.startsWith(prefix) ? absolutePath.substring(prefix.length) : absolutePath;
  }

  /// Turns a stored path back into an absolute one for the current container.
  /// Also repairs absolute paths saved by older versions that point into an
  /// old container: everything after `/Documents/` is kept.
  static String resolveStoredPath(String storedPath) {
    if (!storedPath.startsWith('/')) return '${documentsDir.path}/$storedPath';
    if (File(storedPath).existsSync()) return storedPath;

    final marker = storedPath.indexOf(_documentsMarker);
    if (marker < 0) return storedPath;
    return '${documentsDir.path}/${storedPath.substring(marker + _documentsMarker.length)}';
  }
}
