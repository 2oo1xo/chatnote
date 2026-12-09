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
}
