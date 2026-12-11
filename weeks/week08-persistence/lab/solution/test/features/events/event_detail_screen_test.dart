import 'package:campus_companion/features/events/data/events_repository.dart';
import 'package:campus_companion/features/events/domain/event.dart';
import 'package:campus_companion/features/events/presentation/event_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockEventsRepository extends Mock implements EventsRepository {}

void main() {
  late MockEventsRepository repo;

  final event = Event(
    id: 'e1',
    title: 'Hackathon kickoff',
    start: DateTime(2026, 10, 18, 8, 30),
    venue: Venue.scienceFaculty,
    description: '48 hours.',
    isFree: false,
  );

  setUp(() => repo = MockEventsRepository());

  Widget screen(String id) => ProviderScope(
        overrides: [eventsRepositoryProvider.overrideWithValue(repo)],
        retry: (retryCount, error) => null, // no automatic retries in tests
        child: MaterialApp(home: EventDetailScreen(eventId: id)),
      );

  testWidgets('shows a spinner, then the event', (tester) async {
    when(() => repo.fetchById('e1')).thenAnswer((_) async => event);

    await tester.pumpWidget(screen('e1'));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Hackathon kickoff'), findsWidgets);
    expect(find.text('48 hours.'), findsOneWidget);
    expect(find.text('Paid'), findsOneWidget);
  });

  testWidgets('shows not found for an unknown id', (tester) async {
    when(() => repo.fetchById('x')).thenAnswer((_) async => null);

    await tester.pumpWidget(screen('x'));
    await tester.pumpAndSettle();

    expect(find.text('Event not found'), findsOneWidget);
  });

  testWidgets('shows an error message when the repository throws',
      (tester) async {
    when(() => repo.fetchById('e1')).thenAnswer((_) async => throw Exception('offline'));

    await tester.pumpWidget(screen('e1'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not load event'), findsOneWidget);
  });

  testWidgets('Register shows a snackbar', (tester) async {
    when(() => repo.fetchById('e1')).thenAnswer((_) async => event);
    await tester.pumpWidget(screen('e1'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Register'));
    await tester.pump(); // start the snackbar animation

    expect(find.text('Registered for Hackathon kickoff'), findsOneWidget);
  });
}
