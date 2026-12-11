import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/settings.dart';
import 'settings_repository.dart';

part 'settings_notifier.g.dart';

@riverpod
class SettingsNotifier extends _$SettingsNotifier {
  @override
  Future<Settings> build() async {
    final repo = await ref.watch(settingsRepositoryProvider.future);
    return repo.load();
  }

  Future<void> _update(Settings Function(Settings) change) async {
    final current = state.value ?? const Settings();
    final next = change(current);
    state = AsyncData(next);
    final repo = await ref.read(settingsRepositoryProvider.future);
    await repo.save(next);
  }

  Future<void> setThemeMode(AppThemeMode mode) =>
      _update((s) => s.copyWith(themeMode: mode));

  Future<void> setShowPastEvents(bool value) =>
      _update((s) => s.copyWith(showPastEvents: value));

  /// null follows the device's language.
  Future<void> setLanguage(String? languageCode) =>
      _update((s) => s.copyWith(languageCode: languageCode));
}
