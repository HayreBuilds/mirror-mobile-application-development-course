import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/note.dart';
import 'db/notes_database.dart';

part 'notes_repository.g.dart';

/// What the notes feature needs from storage. The notifier depends on this
/// interface; tests use [InMemoryNotesRepository], the app uses drift.
abstract interface class NotesRepository {
  Future<List<Note>> getAll();
  Future<void> upsert(Note note);
  Future<void> delete(String id);
}

class InMemoryNotesRepository implements NotesRepository {
  InMemoryNotesRepository([List<Note>? initial])
    : _notes = {for (final n in initial ?? const <Note>[]) n.id: n};

  final Map<String, Note> _notes;

  @override
  Future<List<Note>> getAll() async => _notes.values.toList();

  @override
  Future<void> upsert(Note note) async => _notes[note.id] = note;

  @override
  Future<void> delete(String id) async => _notes.remove(id);
}

/// Stores notes in SQLite through drift. Converts between the domain
/// [Note] and drift's generated [NoteRow] here, so nothing else in the app
/// knows the database exists.
class DriftNotesRepository implements NotesRepository {
  DriftNotesRepository(this._db);

  final NotesDatabase _db;

  @override
  Future<List<Note>> getAll() async {
    final rows = await _db.select(_db.notes).get();
    return [for (final r in rows) _toDomain(r)];
  }

  @override
  Future<void> upsert(Note note) {
    return _db.into(_db.notes).insertOnConflictUpdate(_toRow(note));
  }

  @override
  Future<void> delete(String id) {
    return (_db.delete(_db.notes)..where((t) => t.id.equals(id))).go();
  }

  static Note _toDomain(NoteRow r) => Note(
    id: r.id,
    title: r.title,
    body: r.body,
    updatedAt: r.updatedAt,
    isPinned: r.isPinned,
  );

  static NotesCompanion _toRow(Note n) => NotesCompanion(
    id: Value(n.id),
    title: Value(n.title),
    body: Value(n.body),
    updatedAt: Value(n.updatedAt),
    isPinned: Value(n.isPinned),
  );
}

@riverpod
NotesDatabase notesDatabase(Ref ref) {
  final db = NotesDatabase.open();
  ref.onDispose(db.close);
  return db;
}

@riverpod
NotesRepository notesRepository(Ref ref) {
  return DriftNotesRepository(ref.watch(notesDatabaseProvider));
}
