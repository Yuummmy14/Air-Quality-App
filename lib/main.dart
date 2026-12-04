import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/air_quality_service.dart';
import 'services/storage_service.dart';
import 'utils/api_config.dart';
import 'utils/aqi_helper.dart';
import 'widgets/aqi_display_data.dart';
import 'widgets/udara_kita_palette.dart';

void main() {
  runApp(const UdaraKitaApp());
}

/// Root widget aplikasi UdaraKita yang menghubungkan [AirQualityService],
/// [StorageService], dan [HomeScreen].
class UdaraKitaApp extends StatefulWidget {
  const UdaraKitaApp({
    super.key,
    this.airQualityService,
    this.storageService,
    this.defaultCityOverride,
  });

  final AirQualityService? airQualityService;
  final StorageService? storageService;
  final String? defaultCityOverride;

  @override
  State<UdaraKitaApp> createState() => _UdaraKitaAppState();
}

class _UdaraKitaAppState extends State<UdaraKitaApp> {
  late final bool _ownsAirQualityService;
  late final AirQualityService _airQualityService;
  late final StorageService _storageService;

  @override
  void initState() {
    super.initState();
    _ownsAirQualityService = widget.airQualityService == null;
    _airQualityService = widget.airQualityService ?? AirQualityService();
    _storageService = widget.storageService ?? StorageService();
  }

  @override
  void dispose() {
    if (_ownsAirQualityService) {
      _airQualityService.dispose();
    }
    super.dispose();
  }

  String get _fallbackCity {
    if (widget.defaultCityOverride != null) {
      return widget.defaultCityOverride!;
    }
    // Token 'demo' bawaan WAQI hanya mendukung kota 'shanghai'.
    return ApiConfig.waqiToken == 'demo'
        ? 'shanghai'
        : StorageService.defaultCity;
  }

  Future<AqiDisplayData> _fetchDisplayData(String city) async {
    final model = await _airQualityService.fetchAirQuality(city);
    final category = AqiHelper.getCategory(model.aqi);

    return AqiDisplayData(
      cityName: model.cityName,
      aqi: model.aqi,
      categoryLabel: category.label,
      shortCategoryLabel: category.shortLabel,
      healthAdvice: category.healthAdvice,
      categoryColor: category.color,
      categoryBackgroundColor: category.backgroundColor,
      categoryIcon: category.icon,
      dominantPollutant: AqiHelper.formatPollutantName(model.dominantPollutant),
      pm25: model.pm25,
      pm10: model.pm10,
      o3: model.o3,
      no2: model.no2,
      so2: model.so2,
      co: model.co,
      temperature: model.temperature,
      humidity: model.humidity,
      updatedAt: model.updatedAt,
    );
  }

  @override
  Widget build(BuildContext context) {
    final fallbackCity = _fallbackCity;

    return MaterialApp(
      title: 'UdaraKita — Pengecek Kualitas Udara',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: UdaraKitaPalette.primary,
          surface: UdaraKitaPalette.surface,
        ),
        scaffoldBackgroundColor: UdaraKitaPalette.surface,
      ),
      home: HomeScreen(
        onFetchAirQuality: _fetchDisplayData,
        onLoadInitialCity: () =>
            _storageService.getLastCityOrDefault(fallback: fallbackCity),
        onLoadSearchHistory: _storageService.getSearchHistory,
        onCitySearchSucceeded: _storageService.saveLastCity,
        onRemoveHistoryCity: _storageService.removeCityFromHistory,
        onClearHistory: _storageService.clearSearchHistory,
        initialFallbackCity: fallbackCity,
      ),
    );
  }
}
