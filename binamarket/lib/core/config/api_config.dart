/// Backend API configuration.
///
/// Defaults `API_BASE_URL` to `'https://binamarket.onrender.com'` and can be
/// overridden via `--dart-define=API_BASE_URL=...` (pass an empty string to
/// disable sync).
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://binamarket.onrender.com',
  );

  static const String apiKey = String.fromEnvironment(
    'API_KEY',
    defaultValue: '',
  );

  static bool get isEnabled => baseUrl.trim().isNotEmpty;
}
