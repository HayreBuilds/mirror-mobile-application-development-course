import 'package:campus_companion/l10n/generated/app_localizations.dart';
import 'package:campus_companion/l10n/locale_resolution.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  // ignore: unused_local_variable — your tests use it
  const supported = AppLocalizations.supportedLocales;

  // TODO(lab): Task 2 — write these tests before you write
  // resolveAppLocale, run them and see them fail:
  // 1. an unsupported language (French, Swahili) gives English;
  // 2. a supported language with a country (am_ET, en_GB) gives the
  //    supported locale without the country;
  // 3. no locale at all gives English;
  // 4. a widget test: a MaterialApp with locale French and
  //    localeResolutionCallback: resolveAppLocale shows the English
  //    navNotes text, 'Notes'.

  // Given: checks that the app itself uses the function.
  testWidgets('the app passes resolveAppLocale to MaterialApp', (tester) async {
    await pumpApp(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.localeResolutionCallback, resolveAppLocale);
  });
}
