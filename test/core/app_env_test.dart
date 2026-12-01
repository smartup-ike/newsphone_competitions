import 'package:flutter_test/flutter_test.dart';
import 'package:newsphone_competitions/core/config/app_env.dart';
import 'package:newsphone_competitions/flavors/app14614/app14614.dart';
import 'package:newsphone_competitions/flavors/app14800/app14800.dart';

void main() {
  tearDown(AppEnv.reset);

  // Tests run without --dart-define-from-file and without a flavor (= 14614),
  // exactly like a normal 14614 build.
  test('14614 uses the production API by default', () {
    expect(AppEnv.hasBuildOverride, isFalse);
    expect(AppEnv.isProduction, isTrue);
    expect(AppEnv.name, 'production');
    expect(
      AppEnv.apiBaseUrl,
      'https://newsphone-api-560508338889.europe-central2.run.app',
    );
  });

  test('14614 stays on production; 14800 starts on staging', () {
    expect(app14614.defaultBackend, Backend.production);
    expect(app14800.defaultBackend, Backend.staging);
  });

  test('Remote Config can switch the backend', () {
    AppEnv.select(Backend.staging);
    expect(AppEnv.name, 'staging');
    expect(
      AppEnv.apiBaseUrl,
      'https://newsphone-api-staging-560508338889.europe-central2.run.app',
    );
    AppEnv.select(Backend.production);
    expect(AppEnv.apiBaseUrl, Backend.production.url);
  });

  test('only the two known backends are accepted', () {
    expect(Backend.tryParse('production'), Backend.production);
    expect(Backend.tryParse(' Staging '), Backend.staging);
    expect(Backend.tryParse(''), isNull);
    expect(Backend.tryParse(null), isNull);
    expect(Backend.tryParse('https://evil.example.com'), isNull);
  });
}
