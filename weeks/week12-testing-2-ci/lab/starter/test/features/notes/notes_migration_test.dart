import 'package:campus_companion/features/notes/data/db/notes_database.dart';
import 'package:campus_companion/features/notes/data/notes_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../sqlite_test_support.dart';

/// Opens a database that version 1 of the app created (no is_pinned
/// column) with the current NotesDatabase, so the onUpgrade step runs.
void main() {
  setUpAll(configureSqliteForTests);

  test('a version-1 database keeps its notes and gets isPinned', () async {
    final db = NotesDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          // The table as schema version 1 defined it.
          raw.execute(
            'CREATE TABLE notes (id TEXT NOT NULL PRIMARY KEY, '
            'title TEXT NOT NULL, body TEXT NOT NULL, '
            'updated_at INTEGER NOT NULL)',
          );
          raw.execute(
            "INSERT INTO notes VALUES ('n1', 'Old note', 'Kept', 1767225600)",
          );
          // SQLite's user_version is the schema version drift compares
          // with schemaVersion when it opens the database.
          raw.userVersion = 1;
        },
      ),
    );
    addTearDown(db.close);

    final notes = await DriftNotesRepository(db).getAll();

    expect(notes.single.title, 'Old note');
    expect(notes.single.isPinned, isFalse);
  });
}
