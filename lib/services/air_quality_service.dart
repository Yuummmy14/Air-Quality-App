import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/air_quality_model.dart';
import '../utils/api_config.dart';

/// Exception khusus untuk kegagalan pengambilan data kualitas udara.
class AirQualityException implements Exception {
  const AirQualityException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Service untuk mengambil data AQI dari WAQI REST API.
class AirQualityService {
  AirQualityService({http.Client? client, String? token})
      : _ownsClient = client == null,
        _client = client ?? http.Client(),
        _token = token ?? ApiConfig.waqiToken;

  final bool _ownsClient;
  final http.Client _client;
  final String _token;

  /// Mengambil data kualitas udara untuk [city].
  Future<AirQualityModel> fetchAirQuality(String city) async {
    final normalizedCity = city.trim();
    if (normalizedCity.isEmpty) {
      throw const AirQualityException('Nama kota tidak boleh kosong.');
    }

    final uri = Uri.parse(
      '${ApiConfig.waqiBaseUrl}/${Uri.encodeComponent(normalizedCity)}/',
    ).replace(queryParameters: {'token': _token});

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(ApiConfig.requestTimeout);
    } on SocketException {
      throw const AirQualityException(
        'Tidak ada koneksi internet. Periksa jaringan kamu lalu coba lagi.',
      );
    } on TimeoutException {
      throw const AirQualityException(
        'Permintaan melebihi batas waktu. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const AirQualityException(
        'Gagal menghubungi server kualitas udara. Silakan coba lagi.',
      );
    }

    if (response.statusCode != 200) {
      throw AirQualityException(
        'Server mengembalikan error (HTTP ${response.statusCode}).',
      );
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const AirQualityException(
        'Format respons dari server tidak valid.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const AirQualityException(
        'Format respons dari server tidak valid.',
      );
    }

    final status = decoded['status'];
    if (status == 'ok') {
      try {
        return AirQualityModel.fromWaqiJson(
          decoded,
          requestedCity: normalizedCity,
        );
      } on FormatException {
        throw AirQualityException(
          'Data AQI untuk "$normalizedCity" sedang tidak tersedia.',
        );
      }
    }

    if (status == 'error') {
      final rawError = decoded['data']?.toString() ?? '';
      if (rawError.contains('Unknown station')) {
        throw AirQualityException(
          'Kota "$normalizedCity" tidak ditemukan. Periksa ejaan atau coba kota besar terdekat.',
        );
      }
      if (rawError.contains('Invalid key')) {
        if (_token == 'demo') {
          throw const AirQualityException(
            'Token "demo" hanya mendukung kota "shanghai". Gunakan token WAQI pribadi untuk mencari kota lain.',
          );
        }
        throw const AirQualityException(
          'Token WAQI API tidak valid. Periksa konfigurasi token API kamu.',
        );
      }
      if (rawError.contains('Over quota')) {
        throw const AirQualityException(
          'Batas kuota permintaan API tercapai. Coba lagi beberapa saat.',
        );
      }
      throw AirQualityException(
        'Gagal mengambil data kualitas udara: $rawError',
      );
    }

    throw const AirQualityException('Respons server tidak dikenali.');
  }

  /// Menutup [http.Client] internal jika dibuat oleh service ini.
  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
