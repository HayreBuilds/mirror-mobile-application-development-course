import 'package:campus_companion/features/events/data/events_providers.dart';
import 'package:campus_companion/features/events/data/events_repository.dart';
import 'package:campus_companion/features/events/domain/event.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// A fake written by hand: a working EventsRepository that keeps its
/// events in memory and counts how often fetchAll was called. No mocking
/// package is needed, and no answer has to be set up per test. Since
/// week 9 the interface also has create, update and delete, so the fake
/// implements them too.
class CountingEventsRepository implements EventsRepository {
  CountingEventsRepository(List<Event> events) : events = [...events];

  final List<Event> events;
  int fetchAllCalls = 0;

  @override
  Future<List<Event>> fetchAll() async {
    fetchAllCalls++;
    return events;
  }

  @override
  Future<Event?> fetchById(String id) async =>
      events.where((e) => e.id == id).firstOrNull;

  @override
  Future<Event> create(Event event) async {
    events.add(event);
    return event;
  }

  @override
  Future<Event> update(Event event) async {
    final index = events.indexWhere((e) => e.id == event.id);
    if (index == -1) throw StateError('No event ${event.id}');
    events[index] = event;
    return event;
  }

  @override
  Future<void> delete(String id) async =>
      events.removeWhere((e) => e.id == id);
}

void main() {
  final first = Event(
    id: 'e1',
    title: 'Coding club',
    start: DateTime(2026, 10, 1),
    venue: Venue.online,
  );
  final second = Event(
    id: 'e2',
    title: 'Football',
    start: DateTime(2026, 10, 2),
    venue: Venue.online,
  );

  late CountingEventsRepository fake;
  late ProviderContainer container;

  setUp(() {
    fake = CountingEventsRepository([first, second]);
    container = ProviderContainer.test(
      overrides: [eventsRepositoryProvider.overrideWithValue(fake)],
      retry: (retryCount, error) => null,
    );
  });

  test('eventProvider finds an event by id, and null for an unknown id',
      () async {
    expect(await container.read(eventProvider('e2').future), second);
    expect(await container.read(eventProvider('missing').future), isNull);
  });

  test('eventsProvider gives the events and asks the fake once', () async {
    expect(await container.read(eventsProvider.future), [first, second]);
    await container.read(eventsProvider.future);

    expect(fake.fetchAllCalls, 1);
  });
}
