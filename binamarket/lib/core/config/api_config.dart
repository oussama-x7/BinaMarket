/// Backend API configuration.
///
/// Defaults to empty (`''`) so sync is disabled and the app runs purely offline
/// unless `--dart-define=API_BASE_URL=...` is provided.
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const String apiKey = String.fromEnvironment(
    'API_KEY',
    defaultValue: '',
  );

  static bool get isEnabled => baseUrl.trim().isNotEmpty;
}
