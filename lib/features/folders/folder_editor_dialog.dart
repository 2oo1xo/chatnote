import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../data/models/folder.dart';
import '../../data/models/folder_palette.dart';
import '../../shared/widgets/folder_avatar.dart';

/// Create a folder (no [initial]) or edit one. Pops the resulting [Folder],
/// or null when cancelled.
class FolderEditorDialog extends StatefulWidget {
  final Folder? initial;
  const FolderEditorDialog({super.key, this.initial});

  static Future<Folder?> show(BuildContext context, {Folder? initial}) =>
      showDialog<Folder>(context: context, builder: (_) => FolderEditorDialog(initial: initial));

  @override
  State<FolderEditorDialog> createState() => _FolderEditorDialogState();
}

class _FolderEditorDialogState extends State<FolderEditorDialog> {
  late final TextEditingController _name;
  late Color _color;
  late IconData _icon;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initial?.name ?? '');
    _color = widget.initial?.color ?? folderColors.first;
    _icon = widget.initial?.icon ?? folderIcons.first;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(
      context,
      Folder(id: widget.initial?.id ?? generateId('f_'), name: name, icon: _icon, color: _color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEdit ? 'Edit folder' : 'New folder'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: FolderAvatar(icon: _icon, color: _color, radius: 28, iconSize: 26)),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Folder name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            const _SectionLabel('Color'),
            _ColorPicker(selected: _color, onChanged: (c) => setState(() => _color = c)),
            const SizedBox(height: 16),
            const _SectionLabel('Icon'),
            _IconPicker(selected: _icon, color: _color, onChanged: (i) => setState(() => _icon = i)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: _submit, child: Text(_isEdit ? 'Save' : 'Create')),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      );
}

class _ColorPicker extends StatelessWidget {
  final Color selected;
  final ValueChanged<Color> onChanged;
  const _ColorPicker({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final color in folderColors)
          GestureDetector(
            onTap: () => onChanged(color),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: color == selected ? Colors.black : Colors.transparent,
                  width: 2.5,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _IconPicker extends StatelessWidget {
  final IconData selected;
  final Color color;
  final ValueChanged<IconData> onChanged;
  const _IconPicker({required this.selected, required this.color, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    // Capped height so the long icon list doesn't stretch the dialog.
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 200),
      child: SingleChildScrollView(
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final icon in folderIcons) _iconTile(icon, isSelected: icon == selected),
          ],
        ),
      ),
    );
  }

  Widget _iconTile(IconData icon, {required bool isSelected}) {
    return GestureDetector(
      onTap: () => onChanged(icon),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? color : Colors.transparent, width: 2),
        ),
        child: Icon(icon, color: isSelected ? color : Colors.grey.shade700, size: 18),
      ),
    );
  }
}
