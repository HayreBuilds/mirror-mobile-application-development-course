import 'package:campus_companion/features/notes/data/db/notes_database.dart';
import 'package:campus_companion/features/notes/data/notes_repository.dart';
import 'package:campus_companion/features/notes/domain/note.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../sqlite_test_support.dart';

/// Runs against a real SQLite database in memory. Slower than the
/// in-memory fake, so only the repository itself is tested this way.
void main() {
  late NotesDatabase db;
  late DriftNotesRepository repo;

  setUpAll(configureSqliteForTests);

  setUp(() {
    db = NotesDatabase(NativeDatabase.memory());
    repo = DriftNotesRepository(db);
  });

  tearDown(() => db.close());

  final note = Note(
    id: 'n1',
    title: 'T',
    body: 'B',
    updatedAt: DateTime(2026, 1, 1),
  );

  test('upsert then getAll returns the note', () async {
    await repo.upsert(note);
    expect(await repo.getAll(), [note]);
  });

  test('upsert with the same id replaces the row', () async {
    await repo.upsert(note);
    await repo.upsert(note.copyWith(title: 'Changed', isPinned: true));

    final all = await repo.getAll();
    expect(all.single.title, 'Changed');
    expect(all.single.isPinned, isTrue);
  });

  test('delete removes only the row with that id', () async {
    final other = note.copyWith(id: 'n2', title: 'Other');
    await repo.upsert(note);
    await repo.upsert(other);

    await repo.delete('n1');

    expect(await repo.getAll(), [other]);
  });
}
