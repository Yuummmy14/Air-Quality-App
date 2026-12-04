/// Konfigurasi endpoint dan token untuk WAQI (World Air Quality Index) API.
class ApiConfig {
  const ApiConfig._();

  static const String waqiBaseUrl = 'https://api.waqi.info/feed';

  /// Token WAQI API.
  ///
  /// Jalankan aplikasi dengan:
  /// `flutter run --dart-define=WAQI_TOKEN=token_kamu`
  /// Default `'demo'` hanya mendukung pencarian kota `'shanghai'`.
  static const String waqiToken = String.fromEnvironment(
    'WAQI_TOKEN',
    defaultValue: 'demo',
  );

  static const Duration requestTimeout = Duration(seconds: 15);
}
