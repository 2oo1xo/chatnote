import 'package:flutter/material.dart';

import '../../../data/models/folder.dart';
import '../../../shared/widgets/folder_avatar.dart';

enum _MenuAction { exportBackup, importBackup }

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Folder folder;
  final int noteCount;
  final VoidCallback onSearch;
  final VoidCallback onExportBackup;
  final VoidCallback onImportBackup;

  const HomeAppBar({
    super.key,
    required this.folder,
    required this.noteCount,
    required this.onSearch,
    required this.onExportBackup,
    required this.onImportBackup,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      title: Row(children: [
        FolderAvatar.of(folder, radius: 16, iconSize: 16),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(folder.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            Text(
              '$noteCount notes',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.normal),
            ),
          ],
        ),
      ]),
      actions: [
        IconButton(icon: const Icon(Icons.search, color: Colors.black87), onPressed: onSearch),
        PopupMenuButton<_MenuAction>(
          icon: const Icon(Icons.more_vert, color: Colors.black87),
          onSelected: (action) => switch (action) {
            _MenuAction.exportBackup => onExportBackup(),
            _MenuAction.importBackup => onImportBackup(),
          },
          itemBuilder: (_) => [
            _menuItem(_MenuAction.exportBackup, Icons.upload_outlined, 'Export backup'),
            _menuItem(_MenuAction.importBackup, Icons.download_outlined, 'Restore backup'),
          ],
        ),
      ],
    );
  }

  PopupMenuItem<_MenuAction> _menuItem(_MenuAction value, IconData icon, String label) =>
      PopupMenuItem(
        value: value,
        child: Row(children: [Icon(icon, size: 20), const SizedBox(width: 10), Text(label)]),
      );
}
