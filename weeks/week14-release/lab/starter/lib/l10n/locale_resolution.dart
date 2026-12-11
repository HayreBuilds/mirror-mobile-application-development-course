import 'package:flutter/widgets.dart';

/// Chooses the language the app uses for the device's language.
///
/// `app.dart` will pass this function to
/// `MaterialApp.localeResolutionCallback`. Flutter calls it with the
/// device's locale (or the language chosen in Settings) and the locales the
/// app supports.
///
/// - A supported language is used whatever the country:
///   `Locale('am', 'ET')` gives `Locale('am')`.
/// - An unsupported language, or no locale at all, gives English.
///
/// Without this function Flutter falls back to `supported.first`, which is
/// Amharic, because the generated list is in alphabetical order. A phone set
/// to French would then show Amharic.
Locale resolveAppLocale(Locale? deviceLocale, Iterable<Locale> supported) {
  // TODO(lab): Task 2 — write the tests in
  // test/l10n/locale_resolution_test.dart first and see them fail. Then
  // replace this line so that they pass.
  throw UnimplementedError('resolveAppLocale is lab Task 2');
}
