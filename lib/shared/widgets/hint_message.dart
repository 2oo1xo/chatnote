import 'package:flutter/material.dart';

/// Centered icon + message, used for empty states.
class HintMessage extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? detail;
  final double iconSize;
  final Color? iconColor;

  const HintMessage({
    super.key,
    required this.icon,
    required this.message,
    this.detail,
    this.iconSize = 48,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: iconColor ?? Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(message, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          if (detail != null) ...[
            const SizedBox(height: 4),
            Text(detail!, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
          ],
        ],
      ),
    );
  }
}
