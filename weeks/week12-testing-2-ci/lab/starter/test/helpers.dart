import 'dart:async';

import 'package:campus_companion/app.dart';
import 'package:campus_companion/core/router/router.dart';
import 'package:campus_companion/features/events/data/events_providers.dart';
import 'package:campus_companion/features/events/data/events_repository.dart';
import 'package:campus_companion/features/events/data/sample_events.dart';
import 'package:campus_companion/features/events/domain/event.dart';
import 'package:campus_companion/features/auth/data/auth_repository.dart';
import 'package:campus_companion/features/auth/domain/app_user.dart';
import 'package:campus_companion/features/lost_found/data/lost_found_repository.dart';
import 'package:campus_companion/features/notes/data/notes_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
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
/// An AuthRepository backed by a plain stream, so tests can sign a user
/// in and out without Firebase.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository([AppUser? user]) : _user = user {
    _controller.add(user);
  }

  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _user;

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  AppUser? get currentUser => _user;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final user = AppUser(
      uid: 'test-uid',
      email: email,
      displayName: 'Test User',
    );
    _user = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<AppUser> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final user = AppUser(
      uid: 'test-uid',
      email: email,
      displayName: displayName,
    );
    _user = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }
}

/// Overrides that sign a user in and use an in-memory Firestore.
List<Override> signedInOverrides({
  FakeFirebaseFirestore? firestore,
  FakeAuthRepository? auth,
}) {
  final db = firestore ?? FakeFirebaseFirestore();
  return [
    authRepositoryProvider.overrideWithValue(
      auth ??
          FakeAuthRepository(
            const AppUser(
              uid: 'sara',
              email: 'sara@aau.edu.et',
              displayName: 'Sara Bekele',
            ),
          ),
    ),
    lostFoundRepositoryProvider.overrideWithValue(
      FirestoreLostFoundRepository(db),
    ),
  ];
}

/// A ProviderContainer with a signed-in user and an in-memory Firestore,
/// for tests that call notifiers directly instead of through widgets.
ProviderContainer signedInContainer({
  FakeFirebaseFirestore? firestore,
  List<Override> extra = const [],
}) {
  return ProviderContainer.test(
    overrides: [
      ...signedInOverrides(firestore: firestore),
      ...extra,
    ],
  );
}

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
        // The router is created per test with the requested start
        // location; it still watches authState for redirects.
        routerProvider.overrideWith(
          (ref) => createRouter(
            initialLocation: initialLocation,
            signedIn: ref.watch(authStateProvider).value != null,
          ),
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
