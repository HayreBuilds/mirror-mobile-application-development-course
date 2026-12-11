import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/data/settings_notifier.dart';
import 'features/settings/domain/settings.dart';

/// Root widget of Campus Companion.
///
/// Week 5 state: feature-first layout, Riverpod for app state (events,
/// notes, profile), freezed models. See README.md for the roadmap.
class CampusCompanionApp extends ConsumerWidget {
  const CampusCompanionApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(
      settingsProvider.select((s) => s.value?.themeMode ?? AppThemeMode.system),
    );
    return MaterialApp.router(
      title: 'Campus Companion',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: toThemeMode(themeMode),
      routerConfig: router,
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
