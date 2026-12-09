import 'dart:io';

import 'package:flutter/material.dart';

/// Full-screen, zoomable image.
class ImageViewer extends StatelessWidget {
  final String path;
  const ImageViewer({super.key, required this.path});

  static void open(BuildContext context, String path) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ImageViewer(path: path)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, elevation: 0),
      body: Center(child: InteractiveViewer(child: Image.file(File(path)))),
    );
  }
}
