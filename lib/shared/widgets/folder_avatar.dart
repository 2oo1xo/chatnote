import 'package:flutter/material.dart';

import '../../data/models/folder.dart';

/// A folder's icon on a tinted circle.
class FolderAvatar extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double radius;
  final double iconSize;

  const FolderAvatar({
    super.key,
    required this.icon,
    required this.color,
    this.radius = 20,
    this.iconSize = 18,
  });

  FolderAvatar.of(Folder folder, {Key? key, double radius = 20, double iconSize = 18})
      : this(key: key, icon: folder.icon, color: folder.color, radius: radius, iconSize: iconSize);

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: color.withValues(alpha: 0.15),
      child: Icon(icon, color: color, size: iconSize),
    );
  }
}
