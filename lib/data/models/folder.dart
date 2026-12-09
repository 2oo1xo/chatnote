import 'package:flutter/material.dart';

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
        icon: IconData(m['iconCode'], fontFamily: m['iconFont'] ?? 'MaterialIcons'),
        color: Color(m['colorValue']),
      );
}
