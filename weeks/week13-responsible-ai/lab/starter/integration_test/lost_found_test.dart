// Integration tests for the lost-and-found board, with the real Firebase
// SDKs talking to the Firebase emulators (Auth and Firestore, with the
// security rules of weeks/week10-firebase/firebase/firestore.rules).
//
// Start the emulators first (from the repository root):
//   cd weeks/week10-firebase/firebase
//   firebase emulators:start --only auth,firestore,storage
// Then run on a device or an emulator:
//   flutter test integration_test/lost_found_test.dart -d <device-id> \
//     --dart-define=USE_FIREBASE_EMULATOR=true
// On a physical phone, also pass
//   --dart-define=FIREBASE_EMULATOR_HOST=<your computer's address>

import 'package:campus_companion/app.dart';
import 'package:campus_companion/core/firebase/firebase_bootstrap.dart';
import 'package:campus_companion/core/router/router.dart';
import 'package:campus_companion/features/events/data/events_repository.dart';
import 'package:campus_companion/features/lost_found/presentation/lost_found_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'integration_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    if (!useEmulator) {
      throw StateError(
        'Run with --dart-define=USE_FIREBASE_EMULATOR=true: these tests '
        'must never write to a real Firebase project.',
      );
    }
    // The same start-up as main(): Firebase, pointed at the emulators.
    await initialiseFirebase();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    // A new user for every test, signed in, so that tests never depend
    // on each other's accounts.
    final stamp = DateTime.now().millisecondsSinceEpoch;
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: 'test$stamp@example.com',
      password: 'test-password-$stamp',
    );
  });

  tearDown(() async {
    // Deleting the account also signs it out.
    await FirebaseAuth.instance.currentUser?.delete();
  });

  /// Builds the whole app on the board. A second call is a restart: the
  /// new key throws away the old ProviderScope and its providers.
  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          // The events API is not part of these tests.
          eventsRepositoryProvider.overrideWithValue(
            InMemoryEventsRepository(delay: Duration.zero),
          ),
          routerProvider.overrideWith(
            (ref) => createRouter(initialLocation: Routes.lostFound),
          ),
        ],
        child: const CampusCompanionApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Given: shows that the harness works (the emulators answer and the new
  // user is signed in).
  testWidgets('a signed-in user sees the board', (tester) async {
    await launch(tester);
    await pumpUntilFound(tester, find.byType(LostFoundScreen));
    expect(find.byTooltip('New post'), findsOneWidget);
  });

  // Lab Task 2: the behaviour marked "integration" in TEST_LEVELS.md.
  testWidgets('a post is stored in Firestore under my uid and is still on '
      'the board after a restart', (tester) async {
    await launch(tester);
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await tester.tap(find.byTooltip('New post'));
    await tester.pumpAndSettle();
    final title = 'Umbrella ${DateTime.now().millisecondsSinceEpoch}';
    await tester.enterText(
      find.widgetWithText(TextFormField, 'What is it?'),
      title,
    );
    // find.text also matches the text field, so look on the board only.
    final onBoard = find.descendant(
      of: find.byType(LostFoundScreen),
      matching: find.text(title),
    );
    await tester.tap(find.byTooltip('Save'));
    await pumpUntilFound(tester, onBoard);

    // The real security rules accepted the write: the server has the
    // document, with the signed-in user as its author. A fake Firestore
    // in a widget test has no rules, so it cannot show this.
    final stored = await FirebaseFirestore.instance
        .collection('lost_found')
        .where('title', isEqualTo: title)
        .get(const GetOptions(source: Source.server));
    expect(stored.docs, hasLength(1));
    expect(stored.docs.single.data()['authorUid'], uid);

    // Restart: the board is built again from Firestore.
    await launch(tester);
    await pumpUntilFound(tester, onBoard);

    // Clean up, as the author (the rules allow only the author to delete).
    await stored.docs.single.reference.delete();
  });
}
