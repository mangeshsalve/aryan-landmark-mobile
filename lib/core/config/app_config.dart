/// Compile-time environment configuration.
///
/// Values are supplied via `--dart-define` (or `--dart-define-from-file`)
/// at build time so nothing environment-specific — and nothing secret — is
/// hard-coded into source. Anything shipped in the app binary must be
/// treated as discoverable, so only non-secret values (like a base URL)
/// belong here.
///
/// Example:
///   flutter run --dart-define-from-file=config/dev.json
///   flutter build apk --dart-define-from-file=config/prod.json
enum AppEnvironment { development, production }

abstract final class AppConfig {
  static const String _envName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static AppEnvironment get environment =>
      _envName == 'production' ? AppEnvironment.production : AppEnvironment.development;

  static bool get isProduction => environment == AppEnvironment.production;

  /// Base API URL, including the `/api/v1` prefix defined by the backend
  /// OpenAPI contract. Defaults to the Android-emulator loopback address
  /// for a locally running backend during development.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api/v1',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
