import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/note.dart';
import 'notes_repository.dart';

part 'notes_notifier.g.dart';

/// The list of notes, loaded from and written to a [NotesRepository].
///
/// An AsyncNotifier: `build` is asynchronous (it reads storage), so the
/// state is an `AsyncValue<List<Note>>`. Every mutation writes to the
/// repository and then assigns a new list to `state`.
@riverpod
class Notes extends _$Notes {
  NotesRepository get _repo => ref.read(notesRepositoryProvider);

  @override
  Future<List<Note>> build() async {
    final notes = await _repo.getAll();
    return List.unmodifiable(notes);
  }

  List<Note> get _current => state.value ?? const [];

  String _newId() =>
      'n${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';

  /// Adds a note and returns it.
  Future<Note> add({
    required String title,
    required String body,
    DateTime? now,
  }) async {
    final note = Note(
      id: _newId(),
      title: title,
      body: body,
      updatedAt: now ?? DateTime.now(),
    );
    await _repo.upsert(note);
    state = AsyncData(List.unmodifiable([..._current, note]));
    return note;
  }

  /// Replaces the note with the same id. (Named `updateNote` because
  /// AsyncNotifier already has an `update` method.)
  Future<void> updateNote(Note updated, {DateTime? now}) async {
    final stamped = updated.copyWith(updatedAt: now ?? DateTime.now());
    await _repo.upsert(stamped);
    state = AsyncData(
      List.unmodifiable([
        for (final n in _current) n.id == stamped.id ? stamped : n,
      ]),
    );
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    state = AsyncData(List.unmodifiable(_current.where((n) => n.id != id)));
  }

  /// Puts a previously removed note back (used by "Undo" after a swipe).
  Future<void> restore(Note note) async {
    if (_current.any((n) => n.id == note.id)) return;
    await _repo.upsert(note);
    state = AsyncData(List.unmodifiable([..._current, note]));
  }

  /// Copies a note as a new, unpinned note titled '<title> (copy)'.
  Future<Note?> duplicate(String id, {DateTime? now}) async {
    final original = _current.where((n) => n.id == id).firstOrNull;
    if (original == null) return null;
    return add(
      title: '${original.title} (copy)',
      body: original.body,
      now: now,
    );
  }

  Future<void> togglePinned(String id) async {
    final note = _current.where((n) => n.id == id).firstOrNull;
    if (note == null) return;
    final flipped = note.copyWith(isPinned: !note.isPinned);
    await _repo.upsert(flipped);
    state = AsyncData(
      List.unmodifiable([for (final n in _current) n.id == id ? flipped : n]),
    );
  }

  /// Replaces every note (used by JSON import).
  Future<void> replaceAll(List<Note> notes) async {
    for (final n in _current) {
      await _repo.delete(n.id);
    }
    for (final n in notes) {
      await _repo.upsert(n);
    }
    state = AsyncData(List.unmodifiable(notes));
  }
}

/// Derived state: pinned first, then most recently updated. Empty while
/// the notes are still loading.
@riverpod
List<Note> sortedNotes(Ref ref) {
  final notes = [...?ref.watch(notesProvider).value];
  notes.sort((a, b) {
    if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
    return b.updatedAt.compareTo(a.updatedAt);
  });
  return notes;
}

/// One note by id, or null.
@riverpod
Note? noteById(Ref ref, String id) {
  return ref.watch(notesProvider).value?.where((n) => n.id == id).firstOrNull;
}
