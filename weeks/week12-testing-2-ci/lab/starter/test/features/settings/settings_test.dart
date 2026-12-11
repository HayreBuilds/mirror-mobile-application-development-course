import 'package:campus_companion/app.dart';
import 'package:campus_companion/features/settings/data/settings_notifier.dart';
import 'package:campus_companion/features/settings/data/settings_repository.dart';
import 'package:campus_companion/features/settings/domain/settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    // Replaces the platform store with an in-memory map for this test.
    SharedPreferences.setMockInitialValues({});
  });

  test('defaults when nothing is stored', () async {
    final repo = SharedPrefsSettingsRepository(
      await SharedPreferences.getInstance(),
    );
    expect(await repo.load(), const Settings());
  });

  test('save then load round-trips', () async {
    final repo = SharedPrefsSettingsRepository(
      await SharedPreferences.getInstance(),
    );
    const s = Settings(themeMode: AppThemeMode.dark, showPastEvents: false);

    await repo.save(s);

    expect(await repo.load(), s);
  });

  test('an unknown stored theme name falls back to system', () async {
    SharedPreferences.setMockInitialValues({'settings.themeMode': 'purple'});
    final repo = SharedPrefsSettingsRepository(
      await SharedPreferences.getInstance(),
    );
    expect((await repo.load()).themeMode, AppThemeMode.system);
  });

  test('the notifier writes changes through the repository', () async {
    final container = ProviderContainer.test();
    await container.read(settingsProvider.future);

    await container
        .read(settingsProvider.notifier)
        .setThemeMode(AppThemeMode.light);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('settings.themeMode'), 'light');
    expect(
      container.read(settingsProvider).value!.themeMode,
      AppThemeMode.light,
    );
  });

  test('each AppThemeMode maps to the ThemeMode with the same name', () {
    for (final mode in AppThemeMode.values) {
      expect(toThemeMode(mode).name, mode.name);
    }
  });
}
