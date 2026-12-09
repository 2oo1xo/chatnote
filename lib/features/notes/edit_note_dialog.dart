import 'package:flutter/material.dart';

/// Edits the text of a text note. Pops the new text, or null when cancelled.
class EditNoteDialog extends StatefulWidget {
  final String initial;
  const EditNoteDialog({super.key, required this.initial});

  static Future<String?> show(BuildContext context, String initial) =>
      showDialog<String>(context: context, builder: (_) => EditNoteDialog(initial: initial));

  @override
  State<EditNoteDialog> createState() => _EditNoteDialogState();
}

class _EditNoteDialogState extends State<EditNoteDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial)
    ..selection = TextSelection.collapsed(offset: widget.initial.length);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit note'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 3,
        maxLines: 10,
        decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Note text…'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
