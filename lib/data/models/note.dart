enum NoteType {
  text(''),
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
  final String text;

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
    this.filePath,
    this.durationMs,
    required this.createdAt,
    this.editedAt,
    this.folderId,
  });

  /// Text to show in lists: the note's own text, or its type label.
  String get displayText => text.isEmpty ? type.label : text;

  Note withText(String newText) => _copy(text: newText, editedAt: DateTime.now());

  Note inFolder(String? newFolderId) => _copy(folderId: () => newFolderId);

  Note _copy({String? text, DateTime? editedAt, String? Function()? folderId}) => Note(
        id: id,
        type: type,
        text: text ?? this.text,
        filePath: filePath,
        durationMs: durationMs,
        createdAt: createdAt,
        editedAt: editedAt ?? this.editedAt,
        folderId: folderId != null ? folderId() : this.folderId,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.name,
        'text': text,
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
        filePath: m['filePath'],
        durationMs: m['durationMs'],
        createdAt: DateTime.parse(m['createdAt']),
        editedAt: m['editedAt'] != null ? DateTime.parse(m['editedAt']) : null,
        folderId: m['folderId'],
      );
}
