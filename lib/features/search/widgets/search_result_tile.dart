import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../data/models/folder.dart';
import '../../../data/models/note.dart';
import 'highlighted_text.dart';

class SearchResultTile extends StatelessWidget {
  final Note note;
  final Folder? folder;
  final String query;
  final VoidCallback onTap;

  const SearchResultTile({
    super.key,
    required this.note,
    required this.folder,
    required this.query,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = folder?.color ?? Colors.grey.shade500;
    final metaStyle = TextStyle(fontSize: 11, color: Colors.grey.shade500);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
              child: Icon(folder?.icon ?? Icons.inbox_rounded, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HighlightedText(
                    text: note.displayText,
                    query: query,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                    highlightStyle: TextStyle(
                      fontSize: 14,
                      color: color,
                      fontWeight: FontWeight.w700,
                      backgroundColor: color.withValues(alpha: 0.15),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(children: [
                    Text(folder?.name ?? 'Inbox',
                        style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
                    Text(' · ', style: metaStyle.copyWith(color: Colors.grey.shade400)),
                    Text(formatClock(note.createdAt), style: metaStyle),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
