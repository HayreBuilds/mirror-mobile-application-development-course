import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/event.dart';
import '../../../core/network/dio_provider.dart';
import 'rest_events_repository.dart';
import 'sample_events.dart';

part 'events_repository.g.dart';

/// What the app needs from an events data source. The UI and providers
/// depend on this interface; week 9 adds a REST implementation and
/// nothing above this line changes.
abstract interface class EventsRepository {
  Future<List<Event>> fetchAll();
  Future<Event?> fetchById(String id);

  /// Creates the event; the returned copy carries the server-assigned id.
  Future<Event> create(Event event);
  Future<Event> update(Event event);
  Future<void> delete(String id);
}

/// In-memory implementation with a small artificial delay so the loading
/// state is visible.
class InMemoryEventsRepository implements EventsRepository {
  InMemoryEventsRepository({
    List<Event>? events,
    this.delay = const Duration(milliseconds: 400),
  }) : _events = [...events ?? sampleEvents];

  final List<Event> _events;
  final Duration delay;

  @override
  Future<List<Event>> fetchAll() async {
    await Future<void>.delayed(delay);
    return List.unmodifiable(_events);
  }

  @override
  Future<Event?> fetchById(String id) async {
    await Future<void>.delayed(delay);
    return _events.where((e) => e.id == id).firstOrNull;
  }

  int _nextId = 100;

  @override
  Future<Event> create(Event event) async {
    final created = event.copyWith(id: 'e${_nextId++}');
    _events.add(created);
    return created;
  }

  @override
  Future<Event> update(Event event) async {
    final index = _events.indexWhere((e) => e.id == event.id);
    if (index == -1) throw StateError('No event ${event.id}');
    _events[index] = event;
    return event;
  }

  @override
  Future<void> delete(String id) async {
    _events.removeWhere((e) => e.id == id);
  }
}

/// The repository as a provider. Since week 9 the app talks to the REST
/// backend; tests override this with a fake.
@riverpod
EventsRepository eventsRepository(Ref ref) {
  return RestEventsRepository(ref.watch(dioProvider));
}
