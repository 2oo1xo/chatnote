import 'dart:io';

import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';

import '../../../core/formatters.dart';
import '../../../data/models/folder.dart';
import '../../../data/models/note.dart';
import 'image_viewer.dart';
import 'checklist_view.dart';
import 'voice_player.dart';

/// A chat-style bubble for any note type. Long-press to drag it onto a folder,
/// double-tap for the note menu.
class NoteBubble extends StatelessWidget {
  /// Color of notes that are not in any folder.
  static const _unfiledColor = Color(0xFF6B7280);

  static const _radius = BorderRadius.only(
    topLeft: Radius.circular(18),
    topRight: Radius.circular(18),
    bottomLeft: Radius.circular(18),
    bottomRight: Radius.circular(4),
  );

  final Note note;
  final Folder? folder;
  final bool flash;
  final VoidCallback onMenu;

  /// Called with the item index when a checklist box is tapped.
  final ValueChanged<int> onToggleItem;

  const NoteBubble({
    super.key,
    required this.note,
    this.folder,
    this.flash = false,
    required this.onMenu,
    required this.onToggleItem,
  });

  bool get _isImage => note.type == NoteType.image;

  @override
  Widget build(BuildContext context) {
    final color = folder?.color ?? _unfiledColor;

    final bubble = AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      margin: const EdgeInsets.only(bottom: 8),
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.65),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color.withValues(alpha: flash ? 0.30 : 0.12),
        borderRadius: _radius,
        boxShadow: flash
            ? [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 14, spreadRadius: 1)]
            : null,
      ),
      // IntrinsicWidth lets the footer strip span the bubble's full width.
      child: IntrinsicWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: _isImage ? const EdgeInsets.all(4) : const EdgeInsets.fromLTRB(14, 10, 14, 8),
              child: Align(alignment: Alignment.centerLeft, widthFactor: 1, child: _buildContent(context, color)),
            ),
            _buildFooterStrip(color),
          ],
        ),
      ),
    );

    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onDoubleTap: onMenu,
        child: LongPressDraggable<String>(
          data: note.id,
          feedback: Material(
            color: Colors.transparent,
            child: Transform.rotate(angle: -0.03, child: bubble),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: bubble),
          child: bubble,
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Color color) {
    final path = note.filePath;
    return switch (note.type) {
      NoteType.text => Text(
          note.text,
          style: TextStyle(fontSize: 14, color: color.withValues(alpha: 0.95)),
        ),
      NoteType.checklist => ChecklistView(items: note.items, color: color, onToggle: onToggleItem),
      NoteType.image => ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: path != null && File(path).existsSync()
              ? GestureDetector(
                  onTap: () => ImageViewer.open(context, path),
                  child: Image.file(File(path), width: 200, fit: BoxFit.cover),
                )
              : const _BrokenAttachment(),
        ),
      NoteType.file => GestureDetector(
          onTap: path == null ? null : () => OpenFilex.open(path),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.insert_drive_file_outlined, color: color, size: 28),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                note.text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w500),
              ),
            ),
          ]),
        ),
      NoteType.voice => path == null
          ? const _BrokenAttachment()
          : VoicePlayer(path: path, durationMs: note.durationMs ?? 0, color: color),
    };
  }

  /// Bottom band in a deeper shade of the folder color, holding folder name and time.
  Widget _buildFooterStrip(Color color) {
    final style = TextStyle(fontSize: 9, color: color.withValues(alpha: 0.75));
    return Container(
      color: color.withValues(alpha: 0.18),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        if (folder != null) ...[
          Icon(folder!.icon, size: 10, color: color.withValues(alpha: 0.85)),
          const SizedBox(width: 3),
          Text(folder!.name, style: style.copyWith(color: color.withValues(alpha: 0.85))),
          const SizedBox(width: 6),
        ],
        Text(formatClock(note.createdAt), style: style),
        if (note.editedAt != null) ...[
          const SizedBox(width: 4),
          Text('· edited', style: style.copyWith(fontStyle: FontStyle.italic)),
        ],
      ]),
    );
  }
}

/// Placeholder for an attachment whose file is missing.
class _BrokenAttachment extends StatelessWidget {
  const _BrokenAttachment();

  @override
  Widget build(BuildContext context) => Container(
        width: 200,
        height: 120,
        color: Colors.grey.shade200,
        child: const Icon(Icons.broken_image),
      );
}
