import 'package:flutter/material.dart';

import 'features/home/home_screen.dart';

class NoteChatApp extends StatelessWidget {
  const NoteChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NoteChat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F7F8),
      ),
      home: const HomeScreen(),
    );
  }
}
