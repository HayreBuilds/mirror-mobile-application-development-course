// Widget tests for the lecture example (lib/exercises/lecture_testing.dart).
// The golden tests are in lecture_golden_test.dart.
import 'package:campus_companion/exercises/lecture_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a room card shows Free or Busy', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              RoomCard(room: Room(name: 'Room 101', seats: 4, isFree: true)),
              RoomCard(room: Room(name: 'Room 102', seats: 2, isFree: false)),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Free'), findsOneWidget);
    expect(find.text('Busy'), findsOneWidget);
    expect(find.text('4 seats'), findsOneWidget);
  });

  testWidgets('Refresh updates the time on the board', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: RoomBoard(now: () => DateTime(2026, 10, 14, 10, 30))),
    );
    expect(find.text('Last checked at 9:00 AM'), findsOneWidget);

    await tester.tap(find.text('Refresh'));
    await tester.pump();

    expect(find.text('Last checked at 10:30 AM'), findsOneWidget);
    expect(find.byType(RoomCard), findsWidgets);
  });
}
