/// Environment configuration for the DVLD app.
///
/// The base URL is injected via `--dart-define=API_BASE_URL=...` so it is
/// never hardcoded in source. Sensible defaults are provided per platform
/// for local development against DVLD.API running on http://localhost:5040.
///
/// Examples:
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5040/         (Android emulator)
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.50:5040/     (physical device, replace with your machine's LAN IP)
///   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5040/
class Env {
  Env._();

  /// Full API base URL, e.g. http://10.0.2.2:5040/
  /// Always ends with a trailing slash.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5040/',
  );

  /// Base URL without the trailing `/api` segment issues, used to resolve
  /// static file paths returned by the API (e.g. imagePath).
  /// Since apiBaseUrl already has no `/api` suffix, it can be used directly
  /// as the static-files root.
  static String get staticFilesBaseUrl => apiBaseUrl;

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 30);

  /// Toggle verbose HTTP logging (auto-disabled in release builds regardless).
  static const bool enableNetworkLogging = !bool.fromEnvironment(
    'dart.vm.product',
  );
}
