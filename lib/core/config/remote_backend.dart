import 'dart:async';
import 'dart:developer' as developer;

import 'package:firebase_remote_config/firebase_remote_config.dart';

import '../../flavors/flavor_config.dart';
import 'app_env.dart';

/// Lets Firebase Remote Config pick the backend, so 14800 can move from
/// staging to production without a new app version.
///
/// Both apps share one Firebase project, so each has its own key:
/// `api_backend_14614`, `api_backend_14800`. Value: `production` or
/// `staging`. A missing or unknown value keeps the app's default.
///
/// Read once at start-up, before any request; a change applies from the next
/// launch of the app.
class RemoteBackend {
  RemoteBackend._();

  static String get key => 'api_backend_${FlavorConfig.instance.appId}';

  /// Never throws and waits at most a few seconds: with no network the app
  /// starts with the last value it got (or its default).
  static Future<void> load() async {
    if (!FlavorConfig.instance.firebaseEnabled || AppEnv.hasBuildOverride) {
      return;
    }
    try {
      final rc = FirebaseRemoteConfig.instance;
      await rc.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 4),
          minimumFetchInterval: const Duration(minutes: 15),
        ),
      );
      await rc.setDefaults({key: FlavorConfig.instance.defaultBackend.name});
      try {
        await rc.fetchAndActivate().timeout(const Duration(seconds: 5));
      } catch (e) {
        // No network: use the values of the last successful fetch.
        developer.log('RemoteBackend: fetch failed: $e');
        await rc.activate();
      }
      final chosen = Backend.tryParse(rc.getString(key));
      if (chosen != null) AppEnv.select(chosen);
    } catch (e) {
      developer.log('RemoteBackend: keeping ${AppEnv.backend.name}: $e');
    }
  }
}
