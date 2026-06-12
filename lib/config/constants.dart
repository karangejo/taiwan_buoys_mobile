class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:4000',
  );
  static const apiKey = String.fromEnvironment(
    'API_KEY',
    defaultValue: 'dev-api-key',
  );
}
