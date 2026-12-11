import 'dart:convert';

import 'package:campus_companion/features/notes/data/notes_json.dart';
import 'package:campus_companion/features/notes/domain/note.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final notes = [
    Note(
      id: 'n1',
      title: 'A',
      body: 'first\nline',
      updatedAt: DateTime.utc(2026, 1, 2, 3, 4),
    ),
    Note(
      id: 'n2',
      title: 'B',
      body: '',
      updatedAt: DateTime.utc(2026, 5, 6),
      isPinned: true,
    ),
  ];

  test('toJson uses ISO-8601 for dates and plain values otherwise', () {
    final json = notes.first.toJson();
    expect(json['updatedAt'], '2026-01-02T03:04:00.000Z');
    expect(json['isPinned'], isFalse);
  });

  test('encode/decode round-trips every field', () {
    final text = NotesJson.encode(notes);
    final decoded = NotesJson.decode(text);
    expect(decoded, notes);
  });

  test('encode produces a versioned, indented document', () {
    final text = NotesJson.encode(notes);
    final map = jsonDecode(text) as Map<String, dynamic>;
    expect(map['version'], NotesJson.version);
    expect(text, contains('\n  "notes"'));
  });

  test('decode rejects malformed input with FormatException', () {
    expect(() => NotesJson.decode('not json'), throwsFormatException);
    expect(() => NotesJson.decode('[]'), throwsFormatException);
    expect(
      () => NotesJson.decode('{"version": 99, "notes": []}'),
      throwsFormatException,
    );
    expect(
      () => NotesJson.decode('{"version": 1, "notes": {}}'),
      throwsFormatException,
    );
  });
}
