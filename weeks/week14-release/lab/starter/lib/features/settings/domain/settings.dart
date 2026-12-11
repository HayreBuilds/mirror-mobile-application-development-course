import 'package:freezed_annotation/freezed_annotation.dart';

part 'settings.freezed.dart';

/// The theme the user chose. A domain enum in plain Dart: the domain layer
/// does not import Flutter (week 5). `app.dart` turns it into Flutter's
/// `ThemeMode`. The names match `ThemeMode`'s names, so a value stored by
/// name stays readable.
enum AppThemeMode { system, light, dark }

/// User preferences. Small, flat values — the right fit for
/// shared_preferences (key–value storage), not a database.
@freezed
abstract class Settings with _$Settings {
  const factory Settings({
    @Default(AppThemeMode.system) AppThemeMode themeMode,
    @Default(true) bool showPastEvents,

    /// null means "follow the device".
    String? languageCode,
  }) = _Settings;
}
