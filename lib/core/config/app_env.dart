import 'package:flutter/foundation.dart' show kReleaseMode, visibleForTesting;

import '../../flavors/flavor_config.dart';
import 'backend.dart';

export 'backend.dart';

/// Which backend the app talks to.
///
/// 1. Each app has a default backend ([FlavorConfig.defaultBackend]):
///    production for 14614, staging for 14800 until its production backend
///    is ready.
/// 2. Firebase Remote Config can switch it, without a new app version
///    (key `api_backend_<number>`, value `production` or `staging`; see
///    `RemoteBackend` and FLAVORS.md → "Environments").
/// 3. For development only, a debug build can use any URL with a local,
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

  static Backend? _selected;

  /// The backend chosen by Remote Config, or the app's default.
  static Backend get backend =>
      _selected ?? FlavorConfig.instance.defaultBackend;

  /// Called once at start-up with the Remote Config value.
  static void select(Backend backend) => _selected = backend;

  @visibleForTesting
  static void reset() => _selected = null;

  /// `production`, `staging`, … (the env file's name in a debug override).
  static String get name => hasBuildOverride ? _envName : backend.name;

  static bool get isProduction => name == Backend.production.name;

  /// Base URL of the Newsphone API, without a trailing slash.
  static String get apiBaseUrl =>
      hasBuildOverride
          ? _apiUrlOverride.replaceFirst(RegExp(r'/+$'), '')
          : backend.url;
}
