import 'package:flutter/material.dart';

/// Shows a Cancel / confirm dialog. Returns true only when confirmed.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        destructive
            ? TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(confirmLabel, style: const TextStyle(color: Colors.red)),
              )
            : ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: Text(confirmLabel)),
      ],
    ),
  );
  return result == true;
}

/// Runs [task] behind a non-dismissible spinner and closes it afterwards,
/// whether [task] succeeds or throws.
Future<T> runWithProgress<T>(BuildContext context, Future<T> Function() task) async {
  final navigator = Navigator.of(context);
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );
  try {
    return await task();
  } finally {
    navigator.pop();
  }
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// One row in an [showActionSheet].
class SheetAction {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  const SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });
}

/// Bottom sheet listing [actions]. The sheet closes before the action runs.
void showActionSheet(BuildContext context, List<SheetAction> actions, {Widget? header}) {
  showModalBottomSheet(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (header != null) ...[header, const Divider(height: 1)],
          for (final action in actions)
            ListTile(
              leading: Icon(action.icon, color: action.destructive ? Colors.red : null),
              title: Text(
                action.label,
                style: action.destructive ? const TextStyle(color: Colors.red) : null,
              ),
              onTap: () {
                Navigator.pop(ctx);
                action.onTap();
              },
            ),
        ],
      ),
    ),
  );
}
