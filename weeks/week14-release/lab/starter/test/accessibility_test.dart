// Accessibility checks that run like any other test.
//
// `meetsGuideline` walks the rendered tree and reports every violation,
// so these are cheap to add and catch the problems that reviewers and
// users notice first: tap targets that are too small, text with too
// little contrast, and controls a screen reader cannot name.

import 'package:campus_companion/features/events/domain/event.dart';
import 'package:campus_companion/features/events/presentation/event_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'localised_app.dart';

void main() {
  final event = Event(
    id: 'e1',
    title: 'Flutter study group',
    start: DateTime(2026, 10, 14, 16),
    venue: Venue.technology,
    description: 'Weekly session.',
  );

  testWidgets('the event card meets the guidelines', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(
      localisedApp(
        Scaffold(
          body: EventCard(event: event, onTap: () {}),
        ),
      ),
    );

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    handle.dispose();
  });

  testWidgets('the card is announced as one labelled element', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(
      localisedApp(
        Scaffold(
          body: EventCard(event: event, onTap: () {}),
        ),
      ),
    );

    // A screen reader reads one sentence, not five fragments.
    expect(
      find.bySemanticsLabel(RegExp('Flutter study group, Technology faculty')),
      findsOneWidget,
    );
    // The parts are not read a second time as a separate item.
    expect(find.bySemanticsLabel(RegExp('Weekly session')), findsNothing);
    // A screen-reader user can still open the event.
    expect(
      tester.getSemantics(find.byType(EventCard)),
      isSemantics(isButton: true, hasTapAction: true),
    );

    handle.dispose();
  });

  testWidgets('the layout survives a large system font', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: localisedApp(
          Scaffold(
            body: SizedBox(width: 320, child: EventCard(event: event)),
          ),
        ),
      ),
    );

    // Overflow throws in tests, so no exception means the card coped.
    expect(tester.takeException(), isNull);
  });
}
