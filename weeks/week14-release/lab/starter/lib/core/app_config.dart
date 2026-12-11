/// Build-time configuration, set with `--dart-define`.
///
/// One code base, several builds: a development flavour that points at a
/// local backend and a staging Firebase project, and a production
/// flavour that points at the real ones. Nothing here is secret — a key
/// that must stay secret does not belong in a client at all (see
/// `guides/ai-assisted-development.md` and week 13).
enum Flavour {
  development('Campus Companion (dev)', '.dev'),
  staging('Campus Companion (staging)', '.staging'),
  production('Campus Companion', '');

  const Flavour(this.appName, this.idSuffix);

  /// Shown in the launcher and the task switcher, so testers can see
  /// which build is installed.
  final String appName;

  /// Appended to the application id so several flavours can be
  /// installed side by side on one phone.
  final String idSuffix;
}

abstract final class AppConfig {
  // ignore: unused_field — used from Task 4a
  static const _flavourName = String.fromEnvironment(
    'FLAVOUR',
    defaultValue: 'development',
  );

  // TODO(lab): Task 4a — resolve _flavourName to a Flavour (falling back
  // to development), and report whether this is production and whether
  // the banner should be shown.
  static Flavour get flavour => Flavour.development;

  static bool get isProduction => false;

  /// Show a banner on every non-production build, so a screenshot from a
  /// tester always says which build it came from.
  static bool get showFlavourBanner => false;
}
