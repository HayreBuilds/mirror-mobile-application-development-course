import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'notes_database.g.dart';

/// The `notes` table. drift generates a `NoteRow` data class and a
/// `NotesCompanion` for inserts/updates from this definition.
/// (Without @DataClassName drift would call the row class `Note`, which
/// would clash with the domain model.)
@DataClassName('NoteRow')
class Notes extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  DateTimeColumn get updatedAt => dateTime()();
  // Added in schema version 2 — see the migration below.
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Notes])
class NotesDatabase extends _$NotesDatabase {
  NotesDatabase(super.executor);

  /// Opens (or creates) the database file in the app's documents folder.
  NotesDatabase.open() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Each version bump gets a step. Users who installed version 1
      // and update get the new column without losing their notes.
      if (from < 2) {
        await m.addColumn(notes, notes.isPinned);
      }
    },
  );

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'campus_companion.sqlite'));
      // createInBackground runs SQL on a separate isolate so the UI thread
      // never blocks on disk I/O.
      return NativeDatabase.createInBackground(file);
    });
  }
}
