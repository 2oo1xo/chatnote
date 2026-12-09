import 'package:flutter/material.dart';

import '../../../data/models/folder.dart';

/// Vertical list of folders on the left. Notes can be dropped onto a folder.
class FolderRail extends StatelessWidget {
  final List<Folder> folders;
  final String selectedFolderId;
  final Map<String, int> noteCounts;
  final ValueChanged<String> onSelect;
  final void Function(String noteId, String folderId) onNoteDropped;
  final VoidCallback onAddFolder;
  final ValueChanged<Folder> onLongPressFolder;

  const FolderRail({
    super.key,
    required this.folders,
    required this.selectedFolderId,
    required this.noteCounts,
    required this.onSelect,
    required this.onNoteDropped,
    required this.onAddFolder,
    required this.onLongPressFolder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      color: Colors.white,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          for (final folder in folders)
            DragTarget<String>(
              onWillAcceptWithDetails: (_) => true,
              onAcceptWithDetails: (d) => onNoteDropped(d.data, folder.id),
              builder: (context, candidates, _) => GestureDetector(
                onTap: () => onSelect(folder.id),
                onLongPress: () => onLongPressFolder(folder),
                child: _FolderItem(
                  folder: folder,
                  count: noteCounts[folder.id] ?? 0,
                  isSelected: folder.id == selectedFolderId,
                  isHovering: candidates.isNotEmpty,
                ),
              ),
            ),
          _AddFolderButton(onTap: onAddFolder),
        ],
      ),
    );
  }
}

class _FolderItem extends StatelessWidget {
  final Folder folder;
  final int count;
  final bool isSelected;
  final bool isHovering;

  const _FolderItem({
    required this.folder,
    required this.count,
    required this.isSelected,
    required this.isHovering,
  });

  @override
  Widget build(BuildContext context) {
    final color = folder.color;
    final size = isHovering ? 56.0 : 48.0;
    final borderColor = isHovering
        ? color
        : (isSelected ? color.withValues(alpha: 0.6) : Colors.transparent);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: Column(children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color.withValues(alpha: isHovering ? 0.25 : 0.12),
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: isHovering ? 2.5 : 2),
            boxShadow: isHovering
                ? [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 12, spreadRadius: 2)]
                : null,
          ),
          child: Icon(folder.icon, color: color, size: 22),
        ),
        const SizedBox(height: 4),
        Text(
          folder.name,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10,
            color: isSelected ? color : Colors.grey.shade700,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        if (count > 0) Text('$count', style: TextStyle(fontSize: 9, color: Colors.grey.shade500)),
      ]),
    );
  }
}

class _AddFolderButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddFolderButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        child: Column(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade400, width: 1.5),
            ),
            child: Icon(Icons.add, color: Colors.grey.shade500, size: 22),
          ),
          const SizedBox(height: 4),
          Text('New', style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
        ]),
      ),
    );
  }
}
