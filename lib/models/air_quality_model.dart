/// Model data indeks kualitas udara (AQI) dari WAQI API.
class AirQualityModel {
  const AirQualityModel({
    required this.cityName,
    required this.aqi,
    required this.dominantPollutant,
    this.pm25,
    this.pm10,
    this.o3,
    this.no2,
    this.so2,
    this.co,
    this.temperature,
    this.humidity,
    required this.updatedAt,
    this.stationUrl,
  });

  final String cityName;
  final int aqi;
  final String dominantPollutant;
  final double? pm25;
  final double? pm10;
  final double? o3;
  final double? no2;
  final double? so2;
  final double? co;
  final double? temperature;
  final double? humidity;
  final String updatedAt;
  final String? stationUrl;

  /// Memetakan payload JSON WAQI (`status == "ok"`) ke [AirQualityModel].
  factory AirQualityModel.fromWaqiJson(
    Map<String, dynamic> json, {
    String? requestedCity,
  }) {
    final rawData = json['data'];
    if (rawData is! Map<String, dynamic>) {
      throw const FormatException('Data kualitas udara tidak valid.');
    }

    final parsedAqi = _parseAqi(rawData['aqi']);
    if (parsedAqi == null || parsedAqi < 0) {
      throw const FormatException('Nilai AQI sedang tidak tersedia.');
    }

    final rawCity = rawData['city'];
    final cityMap = rawCity is Map<String, dynamic> ? rawCity : null;
    final cityName = _nonEmptyString(cityMap?['name']) ??
        _nonEmptyString(requestedCity) ??
        'Tidak diketahui';
    final stationUrl = _nonEmptyString(cityMap?['url']);

    final dominantPollutant =
        _nonEmptyString(rawData['dominentpol']) ?? '-';

    final rawIaqi = rawData['iaqi'];
    final iaqiMap = rawIaqi is Map<String, dynamic> ? rawIaqi : null;

    final rawTime = rawData['time'];
    final timeMap = rawTime is Map<String, dynamic> ? rawTime : null;
    final updatedAt = _nonEmptyString(timeMap?['s']) ?? '';

    return AirQualityModel(
      cityName: cityName,
      aqi: parsedAqi,
      dominantPollutant: dominantPollutant,
      pm25: _parseIaqiValue(iaqiMap, 'pm25'),
      pm10: _parseIaqiValue(iaqiMap, 'pm10'),
      o3: _parseIaqiValue(iaqiMap, 'o3'),
      no2: _parseIaqiValue(iaqiMap, 'no2'),
      so2: _parseIaqiValue(iaqiMap, 'so2'),
      co: _parseIaqiValue(iaqiMap, 'co'),
      temperature: _parseIaqiValue(iaqiMap, 't'),
      humidity: _parseIaqiValue(iaqiMap, 'h'),
      updatedAt: updatedAt,
      stationUrl: stationUrl,
    );
  }

  static int? _parseAqi(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) {
      return int.tryParse(value.trim());
    }
    return null;
  }

  static double? _parseIaqiValue(Map<String, dynamic>? iaqi, String key) {
    if (iaqi == null) return null;
    final entry = iaqi[key];
    if (entry is! Map<String, dynamic>) return null;
    final rawVal = entry['v'];
    if (rawVal is num) return rawVal.toDouble();
    if (rawVal is String) return double.tryParse(rawVal.trim());
    return null;
  }

  static String? _nonEmptyString(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
