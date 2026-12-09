class ChecklistItem {
  /// Optional list marker (`-`, `*`, `•`, `1.`, `1)`) then an optional box (`[ ]`, `[x]`).
  static final _linePrefix = RegExp(r'^\s*(?:[-*•]|\d+[.)])?\s*(\[[ xX]?\])?\s*');

  final String text;
  final bool done;

  const ChecklistItem(this.text, {this.done = false});

  ChecklistItem toggled() => ChecklistItem(text, done: !done);

  Map<String, dynamic> toMap() => {'text': text, 'done': done};

  factory ChecklistItem.fromMap(Map m) => ChecklistItem(m['text'] ?? '', done: m['done'] == true);

  /// One item per non-empty line, with list markers stripped. `[x]` marks an item done.
  static List<ChecklistItem> parseLines(String text) =>
      text.split('\n').map(_parseLine).whereType<ChecklistItem>().toList();

  static ChecklistItem? _parseLine(String line) {
    final match = _linePrefix.firstMatch(line)!;
    final text = line.substring(match.end).trim();
    if (text.isEmpty) return null;
    return ChecklistItem(text, done: match.group(1)?.toLowerCase() == '[x]');
  }
}
