// Golden (screenshot) tests compare the rendered pixels with a stored
// image. They catch visual changes that no assertion would notice: a
// padding that moved, a colour that changed, text that now wraps.
//
// Create or update the images with:
//   flutter test --update-goldens
// and review the result before committing it — that is the whole point.
//
// Images made on one operating system can differ by a few pixels from
// images made on another. The images in test/goldens/images were made on
// Linux, the same system as the CI runner, so CI checks them with the
// other tests. On Windows or macOS, skip them with `flutter test -x golden`
// (see the week 12 lab, Task 3c).
@Tags(['golden'])
library;

import 'package:campus_companion/core/theme/app_theme.dart';
import 'package:campus_companion/features/events/domain/event.dart';
import 'package:campus_companion/features/events/presentation/event_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final event = Event(
    id: 'e1',
    title: 'Flutter study group',
    start: DateTime(2026, 10, 14, 16),
    venue: Venue.technology,
    description: 'Weekly session: this week, layouts and constraints.',
  );

  Widget frame(Widget child, {ThemeData? theme, double width = 360}) {
    return MaterialApp(
      theme: theme ?? AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: SizedBox(width: width, child: child),
        ),
      ),
    );
  }

  testWidgets('event card, light theme', (tester) async {
    await tester.pumpWidget(frame(EventCard(event: event)));
    await expectLater(
      find.byType(EventCard),
      matchesGoldenFile('images/event_card_light.png'),
    );
  });

  testWidgets('event card, dark theme', (tester) async {
    await tester.pumpWidget(
      frame(EventCard(event: event), theme: AppTheme.dark),
    );
    await expectLater(
      find.byType(EventCard),
      matchesGoldenFile('images/event_card_dark.png'),
    );
  });

  testWidgets('event card with a long title does not overflow', (tester) async {
    await tester.pumpWidget(
      frame(
        EventCard(event: event.copyWith(title: 'A very long title ' * 6)),
        width: 320,
      ),
    );
    await expectLater(
      find.byType(EventCard),
      matchesGoldenFile('images/event_card_long_title.png'),
    );
  });

  testWidgets('event card with large text still fits', (tester) async {
    // Accessibility: users can set the system font much larger.
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
        child: frame(EventCard(event: event)),
      ),
    );
    await expectLater(
      find.byType(EventCard),
      matchesGoldenFile('images/event_card_large_text.png'),
    );
  });
}
