import 'package:flutter/foundation.dart' show kReleaseMode;

import '../../flavors/flavor_config.dart';
import 'backend.dart';

export 'backend.dart';

/// Which backend the app talks to.
///
/// 1. Each app has a fixed backend ([FlavorConfig.defaultBackend]):
///    production for 14614 and 14800.
/// 2. For development only, a debug build can use any URL with a local,
///    git-ignored env file. Release builds ignore it.
///
/// ```bash
/// flutter run --flavor app14800 --dart-define-from-file=env/staging.json
/// ```
class AppEnv {
  AppEnv._();

  static const String _envName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'staging',
  );

  static const String _apiUrlOverride = String.fromEnvironment('API_BASE_URL');

  /// A debug build started with an env file. Only then the app shows the
  /// corner ribbon: store builds always look like the real app.
  static bool get hasBuildOverride =>
      !kReleaseMode && _apiUrlOverride.isNotEmpty;

  /// The app's backend.
  static Backend get backend => FlavorConfig.instance.defaultBackend;

  /// `production`, `staging`, … (the env file's name in a debug override).
  static String get name => hasBuildOverride ? _envName : backend.name;

  static bool get isProduction => name == Backend.production.name;

  /// Base URL of the Newsphone API, without a trailing slash.
  static String get apiBaseUrl =>
      hasBuildOverride
          ? _apiUrlOverride.replaceFirst(RegExp(r'/+$'), '')
          : backend.url;
}
