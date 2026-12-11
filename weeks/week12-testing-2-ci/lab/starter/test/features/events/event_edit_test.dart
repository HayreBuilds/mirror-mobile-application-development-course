import 'package:campus_companion/core/network/app_exception.dart';
import 'package:campus_companion/features/events/data/events_repository.dart';
import 'package:campus_companion/features/events/domain/event.dart';
import 'package:campus_companion/features/events/presentation/event_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

/// A repository whose update always fails, as when the server is stopped.
class _OfflineUpdateRepository extends FakeEventsRepository {
  _OfflineUpdateRepository({super.events});

  @override
  Future<Event> update(Event event) async =>
      throw const NetworkException('No connection to the server');
}

void main() {
  final event = Event(
    id: 'e1',
    title: 'Hackathon kickoff',
    start: DateTime(2026, 10, 18, 8, 30),
    venue: Venue.scienceFaculty,
    description: '48 hours.',
    isFree: false,
  );

  Widget screen(EventsRepository repo) => ProviderScope(
    overrides: [eventsRepositoryProvider.overrideWithValue(repo)],
    retry: (retryCount, error) => null, // no automatic retries in tests
    child: MaterialApp(home: EventDetailScreen(eventId: event.id)),
  );

  Future<void> editTitle(WidgetTester tester, String newTitle) async {
    await tester.tap(find.byTooltip('Edit title'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), newTitle);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('Edit title sends the change through update and shows it', (
    tester,
  ) async {
    final repo = FakeEventsRepository(events: [event]);
    await tester.pumpWidget(screen(repo));
    await tester.pumpAndSettle();

    await editTitle(tester, 'Hackathon final');

    expect(repo.events.single.title, 'Hackathon final');
    expect(repo.events.single.id, 'e1');
    expect(find.text('Hackathon final'), findsWidgets);
    expect(find.text('Hackathon kickoff'), findsNothing);
  });

  testWidgets('Cancel changes nothing', (tester) async {
    final repo = FakeEventsRepository(events: [event]);
    await tester.pumpWidget(screen(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit title'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Something else');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(repo.events.single.title, 'Hackathon kickoff');
    expect(find.text('Hackathon kickoff'), findsWidgets);
  });

  testWidgets('a failed update shows the message and keeps the old title', (
    tester,
  ) async {
    final repo = _OfflineUpdateRepository(events: [event]);
    await tester.pumpWidget(screen(repo));
    await tester.pumpAndSettle();

    await editTitle(tester, 'Hackathon final');

    expect(find.text('No connection to the server'), findsOneWidget);
    expect(find.text('Hackathon kickoff'), findsWidgets);
    expect(repo.events.single.title, 'Hackathon kickoff');
  });
}
