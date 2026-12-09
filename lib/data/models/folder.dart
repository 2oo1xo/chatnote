import 'package:flutter/material.dart';

import 'folder_palette.dart';

class Folder {
  /// The synthetic "All" folder. It is never stored; notes in it have no folderId.
  static const inboxId = 'inbox';
  static const inbox = Folder(
    id: inboxId,
    name: 'All',
    icon: Icons.inbox_rounded,
    color: Color(0xFF6B7280),
  );

  final String id;
  final String name;
  final IconData icon;
  final Color color;

  const Folder({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  bool get isInbox => id == inboxId;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'iconCode': icon.codePoint,
        'iconFont': icon.fontFamily,
        'colorValue': color.toARGB32(),
      };

  factory Folder.fromMap(Map m) => Folder(
        id: m['id'],
        name: m['name'],
        icon: _iconFor(m['iconCode'], m['iconFont'] ?? 'MaterialIcons'),
        color: Color(m['colorValue']),
      );

  /// Icon used when a stored icon isn't in [folderIcons] (e.g. a backup from a
  /// newer app version).
  static const fallbackIcon = Icons.folder_outlined;

  /// Finds the stored icon in the fixed [folderIcons] list. Building a new
  /// `IconData` from the stored number would stop release builds from
  /// stripping unused icons, and `flutter build --release` fails on that.
  static IconData _iconFor(int? codePoint, String fontFamily) {
    for (final icon in folderIcons) {
      if (icon.codePoint == codePoint && (icon.fontFamily ?? 'MaterialIcons') == fontFamily) return icon;
    }
    return fallbackIcon;
  }
}
