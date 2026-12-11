import 'package:campus_companion/features/notes/data/notes_notifier.dart';
import 'package:campus_companion/features/notes/data/notes_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  late Notes notifier;

  setUp(() async {
    // The notifier reads storage in build(); an in-memory repository keeps
    // the test fast and independent of SQLite.
    container = ProviderContainer.test(
      overrides: [
        notesRepositoryProvider.overrideWithValue(InMemoryNotesRepository()),
      ],
    );
    notifier = container.read(notesProvider.notifier);
    await container.read(notesProvider.future); // wait for the initial load
  });

  test('starts empty', () {
    expect(container.read(notesProvider).value, isEmpty);
  });

  test('add appends a note with a unique id', () async {
    final a = await notifier.add(title: 'Buy milk', body: '2 litres');
    final b = await notifier.add(title: 'Second', body: '');

    expect(container.read(notesProvider).value, [a, b]);
    expect(a.id, isNot(b.id));
  });

  test('updateNote replaces the note and bumps updatedAt', () async {
    final note = await notifier.add(
      title: 'Old',
      body: '',
      now: DateTime(2026, 1, 1),
    );

    await notifier.updateNote(
      note.copyWith(title: 'New'),
      now: DateTime(2026, 1, 2),
    );

    final stored = container.read(noteByIdProvider(note.id))!;
    expect(stored.title, 'New');
    expect(stored.updatedAt, DateTime(2026, 1, 2));
  });

  test('remove deletes by id and leaves others', () async {
    final a = await notifier.add(title: 'A', body: '');
    final b = await notifier.add(title: 'B', body: '');

    await notifier.remove(a.id);

    expect(container.read(notesProvider).value, [b]);
    expect(container.read(noteByIdProvider(a.id)), isNull);
  });

  test('togglePinned flips the flag', () async {
    final a = await notifier.add(title: 'A', body: '');

    await notifier.togglePinned(a.id);
    expect(container.read(noteByIdProvider(a.id))!.isPinned, isTrue);

    await notifier.togglePinned(a.id);
    expect(container.read(noteByIdProvider(a.id))!.isPinned, isFalse);
  });

  test('sortedNotes puts pinned first, then most recently updated', () async {
    await notifier.add(title: 'old', body: '', now: DateTime(2026, 1, 1));
    await notifier.add(title: 'newer', body: '', now: DateTime(2026, 1, 3));
    final pinned = await notifier.add(
      title: 'pinned',
      body: '',
      now: DateTime(2026, 1, 2),
    );
    await notifier.togglePinned(pinned.id);

    final sorted = container.read(sortedNotesProvider).map((n) => n.title);

    expect(sorted, ['pinned', 'newer', 'old']);
  });

  test('state is immutable: the exposed list cannot be mutated', () async {
    await notifier.add(title: 'A', body: '');

    expect(
      () => container.read(notesProvider).value!.clear(),
      throwsUnsupportedError,
    );
  });

  test('notes are written to the repository and reloaded', () async {
    final repo = InMemoryNotesRepository();
    final c1 = ProviderContainer.test(
      overrides: [notesRepositoryProvider.overrideWithValue(repo)],
    );
    await c1.read(notesProvider.future);
    await c1.read(notesProvider.notifier).add(title: 'Persisted', body: '');

    // A second container with the same repository sees the note: this is
    // what happens when the app restarts.
    final c2 = ProviderContainer.test(
      overrides: [notesRepositoryProvider.overrideWithValue(repo)],
    );
    final reloaded = await c2.read(notesProvider.future);
    expect(reloaded.map((n) => n.title), ['Persisted']);
  });
}
