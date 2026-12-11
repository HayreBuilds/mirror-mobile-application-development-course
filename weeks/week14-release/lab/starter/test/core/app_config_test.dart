import 'package:campus_companion/core/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

// The same constant AppConfig reads. Run the tests once more with
// `flutter test --dart-define=FLAVOUR=production test/core/app_config_test.dart`
// (and with staging, and with an unknown name) to check the other flavours.
const _defined = String.fromEnvironment('FLAVOUR', defaultValue: 'development');

void main() {
  test('the flavour follows --dart-define=FLAVOUR, '
      'and an unknown name gives development', () {
    final expected =
        Flavour.values.where((f) => f.name == _defined).firstOrNull ??
        Flavour.development;

    expect(AppConfig.flavour, expected);
  });

  test('only production is production, and only production has no banner', () {
    final production = AppConfig.flavour == Flavour.production;

    expect(AppConfig.isProduction, production);
    expect(AppConfig.showFlavourBanner, !production);
  });
}
