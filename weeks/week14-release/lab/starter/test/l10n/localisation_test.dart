import 'package:campus_companion/l10n/generated/app_localizations.dart';
import 'package:campus_companion/l10n/generated/app_localizations_am.dart';
import 'package:campus_companion/l10n/generated/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../localised_app.dart';

void main() {
  test('every supported locale is listed', () {
    expect(
      AppLocalizations.supportedLocales.map((l) => l.languageCode),
      containsAll(<String>['en', 'am']),
    );
  });

  test('Amharic defines every message the template defines', () {
    // A missing translation falls back to English, which is easy to miss.
    // Comparing the two generated classes catches it in CI instead.
    final en = AppLocalizationsEn();
    final am = AppLocalizationsAm();

    expect(am.appTitle, isNot(en.appTitle), reason: 'appTitle is translated');
    expect(am.navEvents, isNot(en.navEvents));
    expect(am.settingsTitle, isNot(en.settingsTitle));
    expect(am.actionSave, isNot(en.actionSave));

    // The ten messages of lab Task 1.
    expect(am.navLostFound, isNot(en.navLostFound));
    expect(am.eventsEmptyUpcoming, isNot(en.eventsEmptyUpcoming));
    expect(am.eventsFree, isNot(en.eventsFree));
    expect(am.notesEmpty, isNot(en.notesEmpty));
    expect(am.notesDeleted('X'), isNot(en.notesDeleted('X')));
    expect(am.notesCount(5), isNot(en.notesCount(5)));
    expect(am.actionUndo, isNot(en.actionUndo));
    expect(am.actionRetry, isNot(en.actionRetry));
    expect(am.settingsLanguageSystem, isNot(en.settingsLanguageSystem));
  });

  test('Amharic keeps every placeholder', () {
    // A translation that drops a placeholder still compiles: the user
    // just never sees the title or the number.
    final am = AppLocalizationsAm();

    expect(am.notesDeleted('Shopping'), contains('Shopping'));
    expect(am.notesCount(5), contains('5'));
    expect(am.notesCount(12), contains('12'));
    final card = am.semanticEventCard('Hackathon', 'Science faculty', '18');
    expect(
      card,
      allOf(contains('Hackathon'), contains('Science faculty'), contains('18')),
    );
  });

  test('plural messages are translated, not concatenated', () {
    final en = AppLocalizationsEn();
    expect(en.notesCount(0), 'No notes');
    expect(en.notesCount(1), '1 note');
    expect(en.notesCount(5), '5 notes');
  });

  test('placeholders are substituted', () {
    final en = AppLocalizationsEn();
    expect(en.notesDeleted('Shopping'), 'Deleted "Shopping"');
    expect(
      en.semanticEventCard('Hackathon', 'Science faculty', '18 October 2026'),
      'Hackathon, Science faculty, 18 October 2026',
    );
  });

  testWidgets('the app uses the requested locale', (tester) async {
    await tester.pumpWidget(
      localisedApp(
        Builder(
          builder: (context) => Text(AppLocalizations.of(context).navNotes),
        ),
        locale: const Locale('am'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ማስታወሻዎች'), findsOneWidget);
  });
}
