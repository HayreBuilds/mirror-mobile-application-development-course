import 'package:campus_companion/features/events/data/events_providers.dart';
import 'package:campus_companion/features/events/data/events_repository.dart';
import 'package:campus_companion/features/events/domain/event.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// A mock records calls and returns what you tell it to. Use a mock when
/// you need to verify *how* the code under test talked to its dependency;
/// use a hand-written fake (see helpers.dart) when you only need canned data.
class MockEventsRepository extends Mock implements EventsRepository {}

void main() {
  late MockEventsRepository repo;
  late ProviderContainer container;

  final sample = Event(
    id: 'e1',
    title: 'Mock event',
    start: DateTime(2026, 10, 1),
    venue: Venue.online,
  );

  setUp(() {
    repo = MockEventsRepository();
    container = ProviderContainer.test(
      overrides: [eventsRepositoryProvider.overrideWithValue(repo)],
      // Riverpod 3 retries a failing provider with increasing delays. In a
      // test that would keep the failure pending; turn it off.
      retry: (retryCount, error) => null,
    );
  });

  test('eventsProvider exposes the repository data', () async {
    when(() => repo.fetchAll()).thenAnswer((_) async => [sample]);

    final events = await container.read(eventsProvider.future);

    expect(events, [sample]);
    verify(() => repo.fetchAll()).called(1);
  });

  test('the value is cached: reading twice fetches once', () async {
    when(() => repo.fetchAll()).thenAnswer((_) async => [sample]);

    await container.read(eventsProvider.future);
    await container.read(eventsProvider.future);

    verify(() => repo.fetchAll()).called(1);
  });

  test('invalidate refetches', () async {
    when(() => repo.fetchAll()).thenAnswer((_) async => [sample]);

    await container.read(eventsProvider.future);
    container.invalidate(eventsProvider);
    await container.read(eventsProvider.future);

    verify(() => repo.fetchAll()).called(2);
  });

  test('a repository error becomes AsyncError', () async {
    // A real network call fails asynchronously, so the mock returns a
    // failed Future rather than throwing synchronously.
    when(
      () => repo.fetchAll(),
    ).thenAnswer((_) async => throw Exception('offline'));

    // Keep the provider alive while we inspect it.
    final sub = container.listen(eventsProvider, (_, _) {});
    await expectLater(container.read(eventsProvider.future), throwsException);

    expect(container.read(eventsProvider), isA<AsyncError<List<Event>>>());
    sub.close();
  });

  test('eventProvider(id) asks the repository for that id', () async {
    when(() => repo.fetchById('e1')).thenAnswer((_) async => sample);
    when(() => repo.fetchById('nope')).thenAnswer((_) async => null);

    expect(await container.read(eventProvider('e1').future), sample);
    expect(await container.read(eventProvider('nope').future), isNull);
    verify(() => repo.fetchById(any())).called(2);
  });
}
