import 'dart:convert';

import 'package:airquality/models/air_quality_model.dart';
import 'package:airquality/services/air_quality_service.dart';
import 'package:airquality/utils/aqi_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('AirQualityModel.fromWaqiJson', () {
    test('parses valid WAQI payload with iaqi pollutants', () {
      final json = <String, dynamic>{
        'status': 'ok',
        'data': <String, dynamic>{
          'aqi': 85,
          'dominentpol': 'pm25',
          'city': <String, dynamic>{
            'name': 'Jakarta, Indonesia',
            'url': 'https://aqicn.org/city/jakarta/',
          },
          'iaqi': <String, dynamic>{
            'pm25': <String, dynamic>{'v': 85},
            'pm10': <String, dynamic>{'v': 42.5},
            'o3': <String, dynamic>{'v': 18},
            'no2': <String, dynamic>{'v': 12},
            'so2': <String, dynamic>{'v': 4},
            'co': <String, dynamic>{'v': 0.8},
            't': <String, dynamic>{'v': 30.2},
            'h': <String, dynamic>{'v': 74},
          },
          'time': <String, dynamic>{
            's': '2026-12-03 23:00:00',
          },
        },
      };

      final model = AirQualityModel.fromWaqiJson(json);

      expect(model.cityName, 'Jakarta, Indonesia');
      expect(model.aqi, 85);
      expect(model.dominantPollutant, 'pm25');
      expect(model.pm25, 85.0);
      expect(model.pm10, 42.5);
      expect(model.o3, 18.0);
      expect(model.no2, 12.0);
      expect(model.so2, 4.0);
      expect(model.co, 0.8);
      expect(model.temperature, 30.2);
      expect(model.humidity, 74.0);
      expect(model.updatedAt, '2026-12-03 23:00:00');
      expect(model.stationUrl, 'https://aqicn.org/city/jakarta/');
    });

    test('throws FormatException when aqi is "-"', () {
      final json = <String, dynamic>{
        'status': 'ok',
        'data': <String, dynamic>{
          'aqi': '-',
          'city': <String, dynamic>{'name': 'Test City'},
        },
      };

      expect(
        () => AirQualityModel.fromWaqiJson(json),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('AqiHelper', () {
    test('returns correct categories across all 6 AQI brackets', () {
      expect(AqiHelper.getCategory(25).label, 'Baik');
      expect(AqiHelper.getCategory(75).label, 'Sedang');
      expect(
        AqiHelper.getCategory(125).label,
        'Tidak Sehat bagi Kelompok Sensitif',
      );
      expect(AqiHelper.getCategory(175).label, 'Tidak Sehat');
      expect(AqiHelper.getCategory(250).label, 'Sangat Tidak Sehat');
      expect(AqiHelper.getCategory(350).label, 'Berbahaya');
    });

    test('formats pollutant codes properly', () {
      expect(AqiHelper.formatPollutantName('pm25'), 'PM2.5');
      expect(AqiHelper.formatPollutantName('pm10'), 'PM10');
      expect(AqiHelper.formatPollutantName('o3'), 'O3');
      expect(AqiHelper.formatPollutantName('-'), '-');
      expect(AqiHelper.formatPollutantName(''), '-');
    });
  });

  group('AirQualityService.fetchAirQuality', () {
    test('returns AirQualityModel when API returns status ok', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/feed/shanghai/');
        expect(request.url.queryParameters['token'], 'demo');
        return http.Response(
          jsonEncode({
            'status': 'ok',
            'data': {
              'aqi': 42,
              'dominentpol': 'pm25',
              'city': {'name': 'Shanghai'},
              'time': {'s': '2026-12-03 22:00:00'},
            },
          }),
          200,
        );
      });

      final service = AirQualityService(client: client, token: 'demo');
      final result = await service.fetchAirQuality('shanghai');

      expect(result.cityName, 'Shanghai');
      expect(result.aqi, 42);
    });

    test('throws AirQualityException on empty city name', () async {
      final service = AirQualityService(
        client: MockClient((_) async => http.Response('', 200)),
      );

      expect(
        () => service.fetchAirQuality('   '),
        throwsA(
          isA<AirQualityException>().having(
            (e) => e.message,
            'message',
            contains('kosong'),
          ),
        ),
      );
    });

    test('throws AirQualityException on Unknown station', () async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({'status': 'error', 'data': 'Unknown station'}),
          200,
        ),
      );
      final service = AirQualityService(client: client, token: 'test-token');

      expect(
        () => service.fetchAirQuality('KotaFiktif'),
        throwsA(
          isA<AirQualityException>().having(
            (e) => e.message,
            'message',
            contains('tidak ditemukan'),
          ),
        ),
      );
    });

    test('throws helpful message on Invalid key with demo token', () async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({'status': 'error', 'data': 'Invalid key'}),
          200,
        ),
      );
      final service = AirQualityService(client: client, token: 'demo');

      expect(
        () => service.fetchAirQuality('jakarta'),
        throwsA(
          isA<AirQualityException>().having(
            (e) => e.message,
            'message',
            contains('shanghai'),
          ),
        ),
      );
    });

    test('throws invalid token message on Invalid key with custom token',
        () async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({'status': 'error', 'data': 'Invalid key'}),
          200,
        ),
      );
      final service = AirQualityService(client: client, token: 'bad-token');

      expect(
        () => service.fetchAirQuality('jakarta'),
        throwsA(
          isA<AirQualityException>().having(
            (e) => e.message,
            'message',
            contains('tidak valid'),
          ),
        ),
      );
    });

    test('throws AirQualityException on HTTP 500', () async {
      final client = MockClient(
        (_) async => http.Response('Internal Server Error', 500),
      );
      final service = AirQualityService(client: client, token: 'demo');

      expect(
        () => service.fetchAirQuality('jakarta'),
        throwsA(
          isA<AirQualityException>().having(
            (e) => e.message,
            'message',
            contains('HTTP 500'),
          ),
        ),
      );
    });

    test('throws AirQualityException on malformed JSON', () async {
      final client = MockClient(
        (_) async => http.Response('{invalid json', 200),
      );
      final service = AirQualityService(client: client, token: 'demo');

      expect(
        () => service.fetchAirQuality('jakarta'),
        throwsA(
          isA<AirQualityException>().having(
            (e) => e.message,
            'message',
            contains('tidak valid'),
          ),
        ),
      );
    });
  });
}
