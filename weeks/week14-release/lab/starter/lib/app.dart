import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_config.dart';
import 'core/router/router.dart';
import 'core/theme/app_theme.dart';
import 'l10n/generated/app_localizations.dart';
import 'features/settings/data/settings_notifier.dart';
import 'features/settings/domain/settings.dart';

/// Root widget of Campus Companion.
///
/// See README.md for the roadmap and the current state of the app.
class CampusCompanionApp extends ConsumerWidget {
  const CampusCompanionApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(
      settingsProvider.select((s) => s.value?.themeMode ?? AppThemeMode.system),
    );
    final languageCode = ref.watch(
      settingsProvider.select((s) => s.value?.languageCode),
    );

    return MaterialApp.router(
      // onGenerateTitle runs after the localisations are loaded, so the
      // name in the task switcher is translated too.
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: toThemeMode(themeMode),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // TODO(lab): Task 2 — when your tests for resolveAppLocale pass,
      // use it here as the localeResolutionCallback. The last test in
      // test/l10n/locale_resolution_test.dart checks this line.
      // null lets Flutter choose from the device's preferred languages.
      locale: languageCode == null ? null : Locale(languageCode),
      routerConfig: router,
      // A visible marker on development and staging builds.
      builder: (context, child) {
        if (!AppConfig.showFlavourBanner || child == null) return child!;
        return Banner(
          message: AppConfig.flavour.name.toUpperCase(),
          location: BannerLocation.topEnd,
          child: child,
        );
      },
    );
  }
}

/// Turns the domain's [AppThemeMode] into Flutter's [ThemeMode]. The
/// domain stays plain Dart; only this presentation code knows Flutter's type.
ThemeMode toThemeMode(AppThemeMode mode) => switch (mode) {
  AppThemeMode.system => ThemeMode.system,
  AppThemeMode.light => ThemeMode.light,
  AppThemeMode.dark => ThemeMode.dark,
};
