import 'package:flutter/material.dart';

import 'app.dart';
import 'core/app_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStorage.init();
  runApp(const NoteChatApp());
}
