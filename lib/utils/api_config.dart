/// Konfigurasi endpoint dan token untuk WAQI (World Air Quality Index) API.
class ApiConfig {
  const ApiConfig._();

  static const String waqiBaseUrl = 'https://api.waqi.info/feed';

  /// Token WAQI API.
  ///
  /// Dapat di-override saat build/run dengan `--dart-define=WAQI_TOKEN=...`.
  static const String waqiToken = String.fromEnvironment(
    'WAQI_TOKEN',
    defaultValue: 'ea97b8f8e46a021574d45f90fce77ebdd318354d',
  );

  static const Duration requestTimeout = Duration(seconds: 15);
}
