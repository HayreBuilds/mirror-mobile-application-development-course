import 'package:campus_companion/features/events/data/events_providers.dart';
import 'package:campus_companion/features/events/data/events_repository.dart';
import 'package:campus_companion/features/events/domain/event.dart';
import 'package:campus_companion/features/events/presentation/event_card.dart';
import 'package:campus_companion/features/events/presentation/event_detail_screen.dart';
import 'package:campus_companion/features/events/presentation/events_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';
import '../../localised_app.dart';

/// Lab 8, Task 4: dates formatted with intl, events sorted by date.
void main() {
  Event event(String id, DateTime start) => Event(
    id: id,
    title: 'Event $id',
    start: start,
    venue: Venue.scienceFaculty,
    description: '',
  );

  // DateFormat.jm() puts a narrow no-break space (U+202F) before AM/PM.
  const nnbsp = ' ';

  testWidgets('the card shows the month and the start time', (tester) async {
    await tester.pumpWidget(
      localisedApp(
        Scaffold(
          body: EventCard(event: event('a', DateTime(2026, 10, 18, 8, 30))),
        ),
      ),
    );

    expect(find.text('Oct'), findsOneWidget);
    expect(
      find.textContaining('8:30${nnbsp}AM', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('the detail shows the weekday, the date and the time', (
    tester,
  ) async {
    final repo = FakeEventsRepository(
      events: [event('a', DateTime(2026, 10, 18, 8, 30))],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [eventsRepositoryProvider.overrideWithValue(repo)],
        retry: (retryCount, error) => null,
        child: localisedApp(const EventDetailScreen(eventId: 'a')),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Sunday, October 18, 2026 8:30${nnbsp}AM'),
      findsOneWidget,
    );
  });

  testWidgets('upcoming: soonest first; past: most recent first', (
    tester,
  ) async {
    final EventsRepository repo = FakeEventsRepository(
      events: [
        event('march', DateTime(2026, 3, 1)),
        event('november', DateTime(2025, 11, 1)),
        event('february', DateTime(2026, 2, 1)),
        event('december', DateTime(2025, 12, 1)),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          eventsRepositoryProvider.overrideWithValue(repo),
          nowProvider.overrideWithValue(DateTime(2026, 1, 1)),
        ],
        retry: (retryCount, error) => null,
        // Narrow, so that the screen shows one list (not a grid).
        child: localisedApp(
          const Scaffold(
            body: Center(
              child: SizedBox(width: 360, height: 800, child: EventsScreen()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    double top(String id) => tester.getTopLeft(find.text('Event $id')).dy;

    expect(top('february'), lessThan(top('march')));

    await tester.tap(find.text('Past'));
    await tester.pumpAndSettle();
    expect(top('december'), lessThan(top('november')));
  });
}
