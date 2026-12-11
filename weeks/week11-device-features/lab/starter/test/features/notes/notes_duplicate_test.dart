import 'package:campus_companion/features/notes/data/notes_notifier.dart';
import 'package:campus_companion/features/notes/data/notes_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  late Notes notifier;

  setUp(() async {
    container = ProviderContainer.test(
      overrides: [
        notesRepositoryProvider.overrideWithValue(InMemoryNotesRepository()),
      ],
    );
    notifier = container.read(notesProvider.notifier);
    await container.read(notesProvider.future);
  });

  test(
    'duplicate creates a new note with "(copy)" appended to the title',
    () async {
      final original = await notifier.add(title: 'Plan', body: 'Body');

      final copy = await notifier.duplicate(original.id);

      expect(copy, isNotNull);
      expect(copy!.title, 'Plan (copy)');
      expect(copy.body, 'Body');
      expect(copy.id, isNot(original.id));
    },
  );

  test('the copy is unpinned even when the original is pinned', () async {
    final original = await notifier.add(title: 'Plan', body: '');
    await notifier.togglePinned(original.id);

    final copy = (await notifier.duplicate(original.id))!;

    expect(copy.isPinned, isFalse);
  });

  test('duplicate uses the given time for updatedAt', () async {
    final original = await notifier.add(
      title: 'Plan',
      body: '',
      now: DateTime(2026, 1, 1),
    );

    final copy = (await notifier.duplicate(
      original.id,
      now: DateTime(2026, 2, 2),
    ))!;

    expect(copy.updatedAt, DateTime(2026, 2, 2));
  });

  test('returns null and changes nothing for an unknown id', () async {
    await notifier.add(title: 'Plan', body: '');

    expect(await notifier.duplicate('missing'), isNull);
    expect(container.read(notesProvider).value!.length, 1);
  });
}
