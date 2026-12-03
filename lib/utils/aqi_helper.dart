import 'package:flutter/material.dart';

/// Informasi kategori AQI beserta warna, ikon, dan saran kesehatan.
class AqiCategoryInfo {
  const AqiCategoryInfo({
    required this.label,
    required this.shortLabel,
    required this.healthAdvice,
    required this.color,
    required this.backgroundColor,
    required this.icon,
  });

  final String label;
  final String shortLabel;
  final String healthAdvice;
  final Color color;
  final Color backgroundColor;
  final IconData icon;
}

/// Helper untuk menentukan kategori kualitas udara (standar US-EPA / WAQI)
/// dan memformat nama polutan.
class AqiHelper {
  const AqiHelper._();

  static AqiCategoryInfo getCategory(int aqi) {
    if (aqi <= 50) {
      return const AqiCategoryInfo(
        label: 'Baik',
        shortLabel: 'Baik',
        healthAdvice:
            'Kualitas udara sangat baik dan minim risiko polusi. Aman untuk beraktivitas di luar ruangan.',
        color: Color(0xFF009966),
        backgroundColor: Color(0xFFE6F5F0),
        icon: Icons.sentiment_very_satisfied_rounded,
      );
    }
    if (aqi <= 100) {
      return const AqiCategoryInfo(
        label: 'Sedang',
        shortLabel: 'Sedang',
        healthAdvice:
            'Kualitas udara dapat diterima. Kelompok yang sangat sensitif sebaiknya mengurangi aktivitas berat di luar.',
        color: Color(0xFFD99B00),
        backgroundColor: Color(0xFFFFF7E0),
        icon: Icons.sentiment_satisfied_rounded,
      );
    }
    if (aqi <= 150) {
      return const AqiCategoryInfo(
        label: 'Tidak Sehat bagi Kelompok Sensitif',
        shortLabel: 'Sensitif',
        healthAdvice:
            'Anak-anak, lansia, dan penderita gangguan pernapasan sebaiknya membatasi aktivitas di luar ruangan.',
        color: Color(0xFFFF7E00),
        backgroundColor: Color(0xFFFFF0E0),
        icon: Icons.sentiment_neutral_rounded,
      );
    }
    if (aqi <= 200) {
      return const AqiCategoryInfo(
        label: 'Tidak Sehat',
        shortLabel: 'Tidak Sehat',
        healthAdvice:
            'Setiap orang mulai berisiko merasakan dampak kesehatan. Gunakan masker dan kurangi aktivitas luar ruang.',
        color: Color(0xFFCC0033),
        backgroundColor: Color(0xFFFAE6EB),
        icon: Icons.sentiment_dissatisfied_rounded,
      );
    }
    if (aqi <= 300) {
      return const AqiCategoryInfo(
        label: 'Sangat Tidak Sehat',
        shortLabel: 'Sangat Tidak Sehat',
        healthAdvice:
            'Peringatan kesehatan: seluruh populasi berisiko terdampak serius. Hindari aktivitas di luar ruangan.',
        color: Color(0xFF660099),
        backgroundColor: Color(0xFFF0E6F5),
        icon: Icons.warning_amber_rounded,
      );
    }
    return const AqiCategoryInfo(
      label: 'Berbahaya',
      shortLabel: 'Berbahaya',
      healthAdvice:
          'Kondisi darurat kesehatan! Tetap berada di dalam ruangan dengan sirkulasi udara tertutup.',
      color: Color(0xFF7E0023),
      backgroundColor: Color(0xFFF3E6EA),
      icon: Icons.dangerous_rounded,
    );
  }

  static String formatPollutantName(String code) {
    final normalized = code.trim().toLowerCase();
    if (normalized.isEmpty || normalized == '-') {
      return '-';
    }
    const labels = <String, String>{
      'pm25': 'PM2.5',
      'pm10': 'PM10',
      'o3': 'O3',
      'no2': 'NO2',
      'so2': 'SO2',
      'co': 'CO',
    };
    return labels[normalized] ?? normalized.toUpperCase();
  }
}
