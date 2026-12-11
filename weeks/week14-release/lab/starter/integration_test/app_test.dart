// Integration tests run the *whole app* on a real device or emulator.
//
//   flutter test integration_test/app_test.dart -d <device-id>
//
// Unlike widget tests they use the real plugins and the real notes
// database on the device, so they are slow and few. They answer the
// question widget tests cannot: "does the app work when everything is
// connected?" The events API is replaced, because these tests are not
// about it.
//
// The first two tests are the lecture example. Lab Task 1 adds the third.

import 'package:campus_companion/app.dart';
import 'package:campus_companion/core/router/router.dart';
import 'package:campus_companion/features/events/data/events_providers.dart';
import 'package:campus_companion/features/events/data/events_repository.dart';
import 'package:campus_companion/features/events/data/sample_events.dart';
import 'package:campus_companion/features/notes/presentation/note_editor_screen.dart';
import 'package:campus_companion/features/notes/presentation/notes_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'integration_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // Settings are kept in memory, so every test starts with the default
    // theme. The notes database is the real file on the device.
    SharedPreferences.setMockInitialValues({});
  });

  /// Builds the whole app. Calling it a second time is a "restart": the
  /// new key makes Flutter throw away the old ProviderScope with all its
  /// providers, so everything is read again from storage. Without the
  /// key, Flutter would keep the old providers and nothing would restart.
  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          eventsRepositoryProvider.overrideWithValue(
            InMemoryEventsRepository(delay: Duration.zero),
          ),
          // A fixed clock before every sample event, so all of them are
          // upcoming whatever the date on the device.
          nowProvider.overrideWithValue(DateTime(2026, 1, 1)),
          routerProvider.overrideWith(
            (ref) => createRouter(initialLocation: Routes.notes),
          ),
        ],
        child: const CampusCompanionApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the events feed loads and a detail opens and closes', (
    tester,
  ) async {
    await launch(tester);

    await tester.tap(find.byIcon(Icons.event_outlined));
    await tester.pumpAndSettle();

    final first = sampleEvents.first;
    await pumpUntilFound(tester, find.text(first.title));

    await tester.tap(find.text(first.title));
    await tester.pumpAndSettle();
    expect(find.text(first.description), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(first.title), findsOneWidget);
  });

  testWidgets('choosing Dark in settings survives a restart', (tester) async {
    await launch(tester);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Dark'))).brightness,
      Brightness.dark,
    );

    await launch(tester);
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.dark,
    );
  });

  testWidgets('a note written in the app is still there after a restart', (
    tester,
  ) async {
    await launch(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.byType(NoteEditorScreen), findsOneWidget);

    // A title that no earlier run can have left behind.
    final title = 'Integration ${DateTime.now().millisecondsSinceEpoch}';
    await tester.enterText(find.widgetWithText(TextFormField, 'Title'), title);
    await tester.pump();
    // find.text also matches the text field, so look in the list only.
    final inList = find.descendant(
      of: find.byType(NotesScreen),
      matching: find.text(title),
    );
    await tester.tap(find.byTooltip('Save'));
    await pumpUntilFound(tester, inList);

    // Restart: the note must come back from the database file.
    await launch(tester);
    await pumpUntilFound(tester, inList);

    // Clean up, so that repeated runs do not fill the device's database.
    await tester.drag(inList, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(inList, findsNothing);
  });
}
