/// The Newsphone backends an app can talk to.
///
/// Only these two exist, so a wrong Remote Config value can never send the
/// app to some other address (see [AppEnv] and `RemoteBackend`).
enum Backend {
  production('https://newsphone-api-560508338889.europe-central2.run.app'),
  staging('https://newsphone-api-staging-560508338889.europe-central2.run.app');

  const Backend(this.url);

  /// Base URL of the API, without a trailing slash.
  final String url;

  /// `production` / `staging` → the backend; anything else → `null`.
  static Backend? tryParse(String? value) {
    final v = value?.trim().toLowerCase();
    for (final b in values) {
      if (b.name == v) return b;
    }
    return null;
  }
}
