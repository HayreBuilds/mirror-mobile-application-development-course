import 'package:campus_companion/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// A MaterialApp with the localisation delegates installed.
///
/// Any widget that calls `AppLocalizations.of(context)` needs them, so
/// tests that build a widget outside the app must use this wrapper. It
/// uses Flutter's own choice of locale; the app's fallback to English is
/// tested in test/l10n/locale_resolution_test.dart.
MaterialApp localisedApp(Widget home, {ThemeData? theme, Locale? locale}) {
  return MaterialApp(
    theme: theme,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    debugShowCheckedModeBanner: false,
    home: home,
  );
}
