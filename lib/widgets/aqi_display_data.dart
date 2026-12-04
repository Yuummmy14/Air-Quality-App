import 'package:flutter/material.dart';

/// Data siap tampil untuk UI hasil pengecekan kualitas udara (AQI).
///
/// Sengaja dipisahkan dari layer API/Storage agar komponen UI di `feat/async-ui`
/// dapat dikembangkan dan diuji secara independen sebelum integrasi akhir.
class AqiDisplayData {
  const AqiDisplayData({
    required this.cityName,
    required this.aqi,
    required this.categoryLabel,
    required this.shortCategoryLabel,
    required this.healthAdvice,
    required this.categoryColor,
    required this.categoryBackgroundColor,
    required this.categoryIcon,
    required this.dominantPollutant,
    this.pm25,
    this.pm10,
    this.o3,
    this.no2,
    this.so2,
    this.co,
    this.temperature,
    this.humidity,
    this.updatedAt = '',
  });

  final String cityName;
  final int aqi;
  final String categoryLabel;
  final String shortCategoryLabel;
  final String healthAdvice;
  final Color categoryColor;
  final Color categoryBackgroundColor;
  final IconData categoryIcon;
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
}
