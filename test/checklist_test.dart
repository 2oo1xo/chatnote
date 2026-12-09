import 'package:chatnote/data/models/checklist_item.dart';
import 'package:chatnote/data/models/note.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChecklistItem.parseLines', () {
    test('one item per non-empty line', () {
      final items = ChecklistItem.parseLines('milk\n\n  eggs  \nbread');
      expect(items.map((i) => i.text), ['milk', 'eggs', 'bread']);
      expect(items.every((i) => !i.done), isTrue);
    });

    test('strips list markers and reads [x] as done', () {
      final items = ChecklistItem.parseLines('- a\n* b\n• c\n1. d\n2) e\n[ ] f\n- [x] g\n[X] h');
      expect(items.map((i) => i.text), ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h']);
      expect(items.map((i) => i.done), [false, false, false, false, false, false, true, true]);
    });

    test('keeps numbers that are not list markers', () {
      expect(ChecklistItem.parseLines('2026 goals').single.text, '2026 goals');
    });
  });

  group('Note checklist', () {
    final note = Note(id: '1', type: NoteType.text, text: 'milk\neggs', createdAt: DateTime(2026));

    test('converts a text note and back', () {
      final list = note.toChecklist();
      expect(list.type, NoteType.checklist);
      expect(list.items.map((i) => i.text), ['milk', 'eggs']);
      expect(list.text, 'milk\neggs');

      final back = list.toggleItem(0).toText();
      expect(back.type, NoteType.text);
      expect(back.items, isEmpty);
      expect(back.text, 'milk\neggs');
    });

    test('toggling changes only that item', () {
      final list = note.toChecklist().toggleItem(1);
      expect(list.items.map((i) => i.done), [false, true]);
      expect(list.doneCount, 1);
    });

    test('editing keeps the check on unchanged lines', () {
      final list = note.toChecklist().toggleItem(0).withItemLines('milk\nbutter');
      expect(list.items.map((i) => i.text), ['milk', 'butter']);
      expect(list.items.map((i) => i.done), [true, false]);
      expect(list.editedAt, isNotNull);
    });

    test('survives a save/load round trip', () {
      final list = note.toChecklist().toggleItem(1);
      final loaded = Note.fromMap(list.toMap());
      expect(loaded.type, NoteType.checklist);
      expect(loaded.items.map((i) => (i.text, i.done)), [('milk', false), ('eggs', true)]);
    });

    test('older notes without items still load', () {
      final loaded = Note.fromMap(note.toMap());
      expect(loaded.items, isEmpty);
      expect(loaded.type, NoteType.text);
    });
  });
}
