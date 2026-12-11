// Golden tests for the lecture example's RoomCard
// (lib/exercises/lecture_testing.dart).
//
// Make or update the images (look at them before you commit them):
//   flutter test --update-goldens test/exercises/lecture_golden_test.dart
//
// The images in test/exercises/images were made on Linux, the operating
// system of the CI runner.
@Tags(['golden'])
library;

import 'package:campus_companion/core/theme/app_theme.dart';
import 'package:campus_companion/exercises/lecture_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const room = Room(name: 'Room 204', seats: 6, isFree: true);

  /// Puts a widget on a plain page of a fixed width, so that the image
  /// depends only on the widget and the theme.
  Widget page(Widget child, {double width = 360}) {
    return MaterialApp(
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: SizedBox(width: width, child: child),
        ),
      ),
    );
  }

  testWidgets('room card, light theme', (tester) async {
    await tester.pumpWidget(page(const RoomCard(room: room)));
    await expectLater(
      find.byType(RoomCard),
      matchesGoldenFile('images/room_card_light.png'),
    );
  });

  testWidgets('room card, text twice as large', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: page(const RoomCard(room: room)),
      ),
    );
    await expectLater(
      find.byType(RoomCard),
      matchesGoldenFile('images/room_card_large_text.png'),
    );
  });
}
