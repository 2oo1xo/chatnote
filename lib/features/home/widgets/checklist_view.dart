import 'package:flutter/material.dart';

import '../../../data/models/checklist_item.dart';

/// Checklist items with tappable boxes, plus a small "2/5" progress line.
class ChecklistView extends StatelessWidget {
  final List<ChecklistItem> items;
  final Color color;
  final ValueChanged<int> onToggle;

  const ChecklistView({super.key, required this.items, required this.color, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final done = items.where((i) => i.done).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) _ItemRow(item: items[i], color: color, onTap: () => onToggle(i)),
        const SizedBox(height: 2),
        Text(
          '$done/${items.length} done',
          style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.6), fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  final ChecklistItem item;
  final Color color;
  final VoidCallback onTap;

  const _ItemRow({required this.item, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              item.done ? Icons.check_box : Icons.check_box_outline_blank,
              size: 18,
              color: color.withValues(alpha: item.done ? 0.6 : 0.95),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                item.text,
                style: TextStyle(
                  fontSize: 14,
                  color: color.withValues(alpha: item.done ? 0.5 : 0.95),
                  decoration: item.done ? TextDecoration.lineThrough : null,
                  decorationColor: color.withValues(alpha: 0.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
