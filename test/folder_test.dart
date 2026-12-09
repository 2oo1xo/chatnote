import 'package:chatnote/data/models/folder.dart';
import 'package:chatnote/data/models/folder_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Folder folderWith(IconData icon) =>
      Folder(id: 'f', name: 'Test', icon: icon, color: folderColors.first);

  test('every palette icon survives a save/load round trip', () {
    for (final icon in folderIcons) {
      expect(Folder.fromMap(folderWith(icon).toMap()).icon, icon, reason: 'icon ${icon.codePoint}');
    }
  });

  test('loads folders saved by earlier versions', () {
    // Exactly what the original app stored: raw code point plus font family.
    final saved = {
      'id': 'work',
      'name': 'Work',
      'iconCode': Icons.work_outline.codePoint,
      'iconFont': 'MaterialIcons',
      'colorValue': 0xFF7F77DD,
    };
    final folder = Folder.fromMap(saved);
    expect(folder.icon, Icons.work_outline);
    expect(folder.color, const Color(0xFF7F77DD));
  });

  test('a missing font family defaults to MaterialIcons', () {
    final saved = folderWith(Icons.lightbulb_outline).toMap()..remove('iconFont');
    expect(Folder.fromMap(saved).icon, Icons.lightbulb_outline);
  });

  test('unknown icons fall back instead of crashing', () {
    final saved = folderWith(Icons.work_outline).toMap()..['iconCode'] = 1;
    expect(Folder.fromMap(saved).icon, Folder.fallbackIcon);
  });

  test('colors keep their exact value', () {
    for (final color in folderColors) {
      final folder = Folder(id: 'f', name: 'x', icon: folderIcons.first, color: color);
      expect(Folder.fromMap(folder.toMap()).color.toARGB32(), color.toARGB32());
    }
  });
}
