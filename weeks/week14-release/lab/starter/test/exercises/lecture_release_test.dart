import 'package:campus_companion/exercises/lecture_release.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('pickPreferredLocale', () {
    const supported = [Locale('am'), Locale('en')];

    test('returns the first preferred language that is supported', () {
      final picked = pickPreferredLocale(const [
        Locale('fr', 'FR'),
        Locale('am', 'ET'),
        Locale('en', 'GB'),
      ], supported);

      expect(picked, const Locale('am'));
    });

    test('falls back when nothing in the list is supported', () {
      final picked = pickPreferredLocale(const [
        Locale('fr'),
        Locale('sw'),
      ], supported);

      expect(picked, const Locale('en'));
    });

    test('falls back when the list is missing', () {
      expect(pickPreferredLocale(null, supported), const Locale('en'));
    });

    test('works as a localeListResolutionCallback', () {
      // A tear-off with an extra optional parameter still has the type
      // that MaterialApp expects.
      const LocaleListResolutionCallback callback = pickPreferredLocale;
      expect(
        callback(const [Locale('sw'), Locale('en', 'US')], supported),
        const Locale('en'),
      );
    });
  });

  group('RoomCard', () {
    Widget wrap(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );

    testWidgets('is read as one labelled button', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;

      await tester.pumpWidget(
        wrap(
          RoomCard(
            room: 'Room 204',
            building: 'Science faculty',
            freeSeats: 12,
            semanticLabel: 'Room 204, Science faculty, 12 free seats',
            onTap: () => taps++,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(RoomCard)),
        isSemantics(
          label: 'Room 204, Science faculty, 12 free seats',
          isButton: true,
          hasTapAction: true,
        ),
      );
      // The parts are not read again as separate items.
      expect(find.bySemanticsLabel(RegExp('Science faculty\n')), findsNothing);

      // A screen-reader user can still activate the card.
      tester.semantics.tap(
        find.semantics.byLabel('Room 204, Science faculty, 12 free seats'),
      );
      expect(taps, 1);

      handle.dispose();
    });

    testWidgets('meets the tap-target and label guidelines', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        wrap(
          RoomCard(
            room: 'Room 204',
            building: 'Science faculty',
            freeSeats: 12,
            semanticLabel: 'Room 204, Science faculty, 12 free seats',
            onTap: () {},
          ),
        ),
      );

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      handle.dispose();
    });

    testWidgets('fits a narrow screen at twice the text size', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: wrap(
            const SizedBox(
              width: 320,
              child: RoomCard(
                room: 'Room 204',
                building: 'Science faculty',
                freeSeats: 12,
                semanticLabel: 'Room 204, Science faculty, 12 free seats',
              ),
            ),
          ),
        ),
      );

      // An overflow is reported as an exception in a test.
      expect(tester.takeException(), isNull);
    });
  });
}
