import 'package:campus_companion/features/auth/data/auth_repository.dart';
import 'package:campus_companion/features/events/presentation/event_detail_screen.dart';
import 'package:campus_companion/features/events/presentation/events_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

/// When is the State of EventsScreen disposed? Its dispose() stops the
/// shake detector, so this decides when the sensor is released. The
/// screen is the first branch of a StatefulShellRoute.indexedStack
/// (router.dart): the shell keeps every branch alive.
void main() {
  State<StatefulWidget> eventsState(WidgetTester tester) =>
      tester.state(find.byType(EventsScreen, skipOffstage: false));

  testWidgets('switching to another tab keeps the events screen', (
    tester,
  ) async {
    await pumpApp(tester);
    final before = eventsState(tester);

    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();

    expect(find.byType(EventsScreen), findsNothing); // not visible
    expect(eventsState(tester), same(before)); // but not disposed
  });

  testWidgets('opening an event keeps the events screen', (tester) async {
    await pumpApp(tester);
    final before = eventsState(tester);

    await tester.tap(find.text('Flutter study group'));
    await tester.pumpAndSettle();

    expect(find.byType(EventDetailScreen), findsOneWidget);
    expect(eventsState(tester), same(before));
  });

  testWidgets('putting the app in the background keeps the events screen', (
    tester,
  ) async {
    await pumpApp(tester);
    final before = eventsState(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(eventsState(tester), same(before));
  });

  testWidgets('signing in builds a new router, which replaces the screen', (
    tester,
  ) async {
    final auth = FakeAuthRepository();
    await pumpApp(
      tester,
      overrides: [authRepositoryProvider.overrideWithValue(auth)],
    );
    final before = eventsState(tester);

    await auth.signIn(email: 'sara@aau.edu.et', password: 'secret1');
    await tester.pumpAndSettle();

    expect(eventsState(tester), isNot(same(before)));
  });
}
