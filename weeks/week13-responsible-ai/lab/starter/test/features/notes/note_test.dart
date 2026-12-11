// Unit tests for the Note model, written in lab 6 (Task 1). The cases
// come from the rule for preview(), including the exact boundary.

import 'package:campus_companion/features/notes/domain/note.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Note note({String title = 't', String body = 'b'}) =>
      Note(id: 'n1', title: title, body: body, updatedAt: DateTime(2026));

  group('Note.isEmpty', () {
    test('is false when only the title has text', () {
      final n = note(title: 'Shopping', body: '');
      expect(n.isEmpty, isFalse);
    });

    test(
      'is true when the title and body contain only spaces and line breaks',
      () {
        final n = note(title: '  ', body: '\n ');
        expect(n.isEmpty, isTrue);
      },
    );

    test('is false when only the body has text', () {
      expect(note(title: '', body: 'x').isEmpty, isFalse);
    });
  });

  group('Note.preview', () {
    test('returns the first line of a body with two lines', () {
      expect(note(body: 'Milk\nBread').preview(), 'Milk');
    });

    test('ignores blank lines at the start of the body', () {
      expect(note(body: '\n\n  Milk\nBread').preview(), 'Milk');
    });

    test('returns a line of exactly maxLength characters unchanged', () {
      expect(note(body: 'abcde').preview(maxLength: 5), 'abcde');
    });

    test('cuts a line one character longer than maxLength', () {
      expect(note(body: 'abcdef').preview(maxLength: 5), 'abcde…');
    });

    test('cuts long lines at maxLength with an ellipsis', () {
      final p = note(body: 'a' * 100).preview(maxLength: 10);
      expect(p, '${'a' * 10}…');
    });

    test('removes trailing spaces before the ellipsis', () {
      expect(note(body: 'hello world again').preview(maxLength: 6), 'hello…');
    });

    test('gives an empty string for an empty body', () {
      expect(note(body: '').preview(), '');
    });
  });
}
