import 'checklist_item.dart';

enum NoteType {
  text(''),
  checklist('☑️ Checklist'),
  image('📷 Photo'),
  file('📎 File'),
  voice('🎤 Voice message');

  /// Fallback label for notes that have no text of their own.
  final String label;
  const NoteType(this.label);
}

class Note {
  final String id;
  final NoteType type;

  /// Text body for text notes, file name for file notes, empty otherwise.
  /// For checklists it holds the item texts, one per line, so search and
  /// older app versions still see the content.
  final String text;

  /// Checklist items; empty for every other type.
  final List<ChecklistItem> items;

  /// Absolute path of the attachment (image, file or voice).
  final String? filePath;

  /// Voice note length.
  final int? durationMs;

  final DateTime createdAt;

  /// Null when the note was never edited.
  final DateTime? editedAt;

  /// Null means the note is unfiled (shown only under "All").
  final String? folderId;

  const Note({
    required this.id,
    required this.type,
    required this.text,
    this.items = const [],
    this.filePath,
    this.durationMs,
    required this.createdAt,
    this.editedAt,
    this.folderId,
  });

  /// Text to show in lists: the note's own text, or its type label.
  String get displayText => text.isEmpty ? type.label : text;

  /// Text notes and checklists can be edited and converted into each other.
  bool get isEditable => type == NoteType.text || type == NoteType.checklist;

  int get doneCount => items.where((i) => i.done).length;

  Note withText(String newText) => _copy(text: newText, editedAt: DateTime.now());

  Note inFolder(String? newFolderId) => _copy(folderId: () => newFolderId);

  // ── Checklist ─────────────────────────────────────────────

  /// Each line of a text note becomes an unchecked item.
  Note toChecklist() => _withItems(ChecklistItem.parseLines(text), type: NoteType.checklist);

  /// Back to a plain text note, one line per item; checked state is dropped.
  Note toText() => _copy(type: NoteType.text, items: const []);

  Note toggleItem(int index) => _withItems([
        for (var i = 0; i < items.length; i++) i == index ? items[i].toggled() : items[i],
      ]);

  /// Replaces the items with [lines], keeping the checked state of lines
  /// whose text did not change.
  Note withItemLines(String lines) {
    final wasDone = {for (final item in items) item.text: item.done};
    final updated = ChecklistItem.parseLines(lines)
        .map((item) => ChecklistItem(item.text, done: item.done || (wasDone[item.text] ?? false)))
        .toList();
    return _withItems(updated, editedAt: DateTime.now());
  }

  Note _withItems(List<ChecklistItem> newItems, {NoteType? type, DateTime? editedAt}) => _copy(
        type: type,
        items: newItems,
        text: newItems.map((i) => i.text).join('\n'),
        editedAt: editedAt,
      );

  Note _copy({
    NoteType? type,
    String? text,
    List<ChecklistItem>? items,
    DateTime? editedAt,
    String? Function()? folderId,
  }) =>
      Note(
        id: id,
        type: type ?? this.type,
        text: text ?? this.text,
        items: items ?? this.items,
        filePath: filePath,
        durationMs: durationMs,
        createdAt: createdAt,
        editedAt: editedAt ?? this.editedAt,
        folderId: folderId != null ? folderId() : this.folderId,
      );

  // ── Storage ───────────────────────────────────────────────

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.name,
        'text': text,
        if (items.isNotEmpty) 'items': items.map((i) => i.toMap()).toList(),
        'filePath': filePath,
        'durationMs': durationMs,
        'createdAt': createdAt.toIso8601String(),
        'editedAt': editedAt?.toIso8601String(),
        'folderId': folderId,
      };

  factory Note.fromMap(Map m) => Note(
        id: m['id'],
        type: NoteType.values.firstWhere((e) => e.name == m['type'], orElse: () => NoteType.text),
        text: m['text'] ?? '',
        items: [for (final raw in (m['items'] as List?) ?? const []) ChecklistItem.fromMap(raw as Map)],
        filePath: m['filePath'],
        durationMs: m['durationMs'],
        createdAt: DateTime.parse(m['createdAt']),
        editedAt: m['editedAt'] != null ? DateTime.parse(m['editedAt']) : null,
        folderId: m['folderId'],
      );
}
