// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appTitle => 'የግቢ አጋር';

  @override
  String get navEvents => 'ዝግጅቶች';

  @override
  String get navNotes => 'ማስታወሻዎች';

  @override
  String get navLostFound => 'Lost & found';

  @override
  String get navProfile => 'መገለጫ';

  @override
  String get eventsUpcoming => 'የሚመጡ';

  @override
  String get eventsPast => 'ያለፉ';

  @override
  String get eventsEmptyUpcoming => 'No upcoming events';

  @override
  String get eventsFree => 'Free';

  @override
  String get notesEmpty => 'No notes yet. Tap + to add one.';

  @override
  String get notesUntitled => '(ርዕስ የለውም)';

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
  String get actionSave => 'አስቀምጥ';

  @override
  String get actionCancel => 'ሰርዝ';

  @override
  String get actionDelete => 'አጥፋ';

  @override
  String get actionRetry => 'Retry';

  @override
  String get settingsTitle => 'ቅንብሮች';

  @override
  String get settingsAppearance => 'መልክ';

  @override
  String get settingsThemeSystem => 'የስርዓቱ';

  @override
  String get settingsThemeLight => 'ብሩህ';

  @override
  String get settingsThemeDark => 'ጨለማ';

  @override
  String get settingsShowPastEvents => 'ያለፉ ዝግጅቶችን አሳይ';

  @override
  String get settingsLanguage => 'ቋንቋ';

  @override
  String get settingsLanguageSystem => 'System language';

  @override
  String semanticEventCard(String title, String venue, String date) {
    return '$title, $venue, $date';
  }

  @override
  String get semanticPinNote => 'ማስታወሻ ሰካ';

  @override
  String get semanticUnpinNote => 'ማስታወሻ ንቀል';
}
