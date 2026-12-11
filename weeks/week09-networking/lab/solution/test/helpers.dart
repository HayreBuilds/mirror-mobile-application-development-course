import 'package:campus_companion/app.dart';
import 'package:campus_companion/core/router/router.dart';
import 'package:campus_companion/features/events/data/events_providers.dart';
import 'package:campus_companion/features/events/data/events_repository.dart';
import 'package:campus_companion/features/events/data/sample_events.dart';
import 'package:campus_companion/features/events/domain/event.dart';
import 'package:campus_companion/features/notes/data/notes_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
// `Override` (the type of a provider override) lives in misc.dart in
// Riverpod 3.
import 'package:riverpod/misc.dart' show Override;

/// A repository with no delay and optional failure, for tests.
class FakeEventsRepository implements EventsRepository {
  FakeEventsRepository({List<Event>? events, this.fail = false})
    : events = [...events ?? sampleEvents];

  final List<Event> events;
  final bool fail;

  @override
  Future<List<Event>> fetchAll() async {
    if (fail) throw Exception('network down');
    return [...events]; // a copy: callers must not share our list
  }

  @override
  Future<Event?> fetchById(String id) async {
    if (fail) throw Exception('network down');
    return events.where((e) => e.id == id).firstOrNull;
  }

  int _nextId = 100;

  @override
  Future<Event> create(Event event) async {
    if (fail) throw Exception('network down');
    final created = event.copyWith(id: 'e${_nextId++}');
    events.add(created);
    return created;
  }

  @override
  Future<Event> update(Event event) async {
    final i = events.indexWhere((e) => e.id == event.id);
    events[i] = event;
    return event;
  }

  @override
  Future<void> delete(String id) async {
    if (fail) throw Exception('network down');
    events.removeWhere((e) => e.id == id);
  }
}

/// The ProviderContainer behind the running app, for tests that want to
/// change state directly instead of through the UI.
ProviderContainer readContainer(WidgetTester tester) {
  return ProviderScope.containerOf(
    tester.element(find.byType(CampusCompanionApp)),
  );
}

/// A clock before every sample event, so all of them are "upcoming".
final testClock = DateTime(2026, 1, 1);

/// Pumps the whole app with fast fakes. Extra [overrides] win over the
/// defaults here because they come later in the list.
/// Call before pumpApp when a test touches settings; the app reads
/// shared_preferences at start-up.
void useInMemoryPreferences() => SharedPreferences.setMockInitialValues({});

Future<void> pumpApp(
  WidgetTester tester, {
  String initialLocation = Routes.events,
  List<Override> overrides = const [],
}) async {
  useInMemoryPreferences();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        routerProvider.overrideWithValue(
          createRouter(initialLocation: initialLocation),
        ),
        eventsRepositoryProvider.overrideWithValue(FakeEventsRepository()),
        nowProvider.overrideWithValue(testClock),
        // No SQLite in widget tests: notes live in memory.
        notesRepositoryProvider.overrideWithValue(InMemoryNotesRepository()),
        ...overrides,
      ],
      retry: (retryCount, error) => null, // no automatic retries in tests
      child: const CampusCompanionApp(),
    ),
  );
  await tester.pumpAndSettle();
}
