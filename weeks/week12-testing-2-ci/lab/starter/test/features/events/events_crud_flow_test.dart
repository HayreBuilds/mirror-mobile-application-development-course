import 'package:campus_companion/core/router/router.dart';
import 'package:campus_companion/features/events/data/sample_events.dart';
import 'package:campus_companion/features/events/presentation/new_event_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  testWidgets('creating an event adds it to the feed', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('New event'));
    await tester.pumpAndSettle();
    expect(find.byType(NewEventScreen), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Robotics demo',
    );
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();

    expect(find.byType(NewEventScreen), findsNothing);
    expect(find.text('Robotics demo'), findsOneWidget);
  });

  testWidgets('an empty title is rejected before any request', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('New event'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Save'));
    await tester.pump();

    expect(find.text('A title is required'), findsOneWidget);
    expect(find.byType(NewEventScreen), findsOneWidget);
  });

  testWidgets('deleting from the detail removes the event', (tester) async {
    await pumpApp(tester);
    final first = sampleEvents.first;

    await tester.tap(find.text(first.title));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text(first.title), findsNothing);
  });

  testWidgets('pull to refresh re-fetches', (tester) async {
    await pumpApp(tester, initialLocation: Routes.events);

    // The default test window is 800 px wide, so the feed is a GridView;
    // Scrollable matches both layouts.
    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pump(); // start the indicator
    await tester.pumpAndSettle();

    expect(find.byType(RefreshIndicator), findsWidgets);
    expect(find.text(sampleEvents.first.title), findsOneWidget);
  });
}
