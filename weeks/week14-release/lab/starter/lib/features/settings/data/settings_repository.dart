import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/settings.dart';

part 'settings_repository.g.dart';

abstract interface class SettingsRepository {
  Future<Settings> load();
  Future<void> save(Settings settings);
}

/// Stores each field under its own key. shared_preferences keeps values
/// in the platform's preference store (SharedPreferences on Android,
/// NSUserDefaults on iOS); reads are cached in memory after the first load.
class SharedPrefsSettingsRepository implements SettingsRepository {
  SharedPrefsSettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _themeKey = 'settings.themeMode';
  static const _pastEventsKey = 'settings.showPastEvents';
  static const _languageKey = 'settings.languageCode';

  @override
  Future<Settings> load() async {
    // Store the enum's name, not its index: names survive reordering.
    final themeName = _prefs.getString(_themeKey);
    final theme =
        AppThemeMode.values.where((m) => m.name == themeName).firstOrNull ??
        AppThemeMode.system;
    return Settings(
      themeMode: theme,
      showPastEvents: _prefs.getBool(_pastEventsKey) ?? true,
      languageCode: _prefs.getString(_languageKey),
    );
  }

  @override
  Future<void> save(Settings settings) async {
    await _prefs.setString(_themeKey, settings.themeMode.name);
    await _prefs.setBool(_pastEventsKey, settings.showPastEvents);
    final language = settings.languageCode;
    if (language == null) {
      await _prefs.remove(_languageKey);
    } else {
      await _prefs.setString(_languageKey, language);
    }
  }
}

@riverpod
Future<SettingsRepository> settingsRepository(Ref ref) async {
  final prefs = await SharedPreferences.getInstance();
  return SharedPrefsSettingsRepository(prefs);
}
