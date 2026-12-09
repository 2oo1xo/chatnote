import 'package:hive_flutter/hive_flutter.dart';

import '../../core/app_storage.dart';
import '../models/folder.dart';

class FolderRepository {
  Box get _box => Hive.box(AppStorage.foldersBox);

  List<Folder> getAll() => _box.values.map((m) => Folder.fromMap(m as Map)).toList();

  void save(Folder folder) => _box.put(folder.id, folder.toMap());

  void delete(String id) => _box.delete(id);
}
