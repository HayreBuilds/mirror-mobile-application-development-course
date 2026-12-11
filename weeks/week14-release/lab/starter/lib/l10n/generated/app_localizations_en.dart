// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Campus Companion';

  @override
  String get navEvents => 'Events';

  @override
  String get navNotes => 'Notes';

  @override
  String get navLostFound => 'Lost & found';

  @override
  String get navProfile => 'Profile';

  @override
  String get eventsUpcoming => 'Upcoming';

  @override
  String get eventsPast => 'Past';

  @override
  String get eventsEmptyUpcoming => 'No upcoming events';

  @override
  String get eventsFree => 'Free';

  @override
  String get notesEmpty => 'No notes yet. Tap + to add one.';

  @override
  String get notesUntitled => '(untitled)';

  @override
  String notesDeleted(String title) {
    return 'Deleted \"$title\"';
  }

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
      zero: 'No notes',
    );
    return '$_temp0';
  }

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionRetry => 'Retry';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsShowPastEvents => 'Show past events';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System language';

  @override
  String semanticEventCard(String title, String venue, String date) {
    return '$title, $venue, $date';
  }

  @override
  String get semanticPinNote => 'Pin note';

  @override
  String get semanticUnpinNote => 'Unpin note';
}
