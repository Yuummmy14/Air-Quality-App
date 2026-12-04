import 'dart:convert';

import 'package:airquality/main.dart';
import 'package:airquality/services/air_quality_service.dart';
import 'package:airquality/services/storage_service.dart';
import 'package:airquality/widgets/aqi_error_widget.dart';
import 'package:airquality/widgets/aqi_result_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _waqiOkResponse({
  required String cityName,
  required int aqi,
  double pm25 = 9.2,
  double pm10 = 18.4,
  double temp = 24,
}) {
  return http.Response(
    jsonEncode({
      'status': 'ok',
      'data': {
        'aqi': aqi,
        'dominentpol': 'pm25',
        'city': {'name': cityName},
        'iaqi': {
          'pm25': {'v': pm25},
          'pm10': {'v': pm10},
          't': {'v': temp},
        },
        'time': {'s': '2026-12-04 14:00:00'},
      },
    }),
    200,
  );
}

void main() {
  group('UdaraKitaApp End-to-End Integration', () {
    testWidgets(
      'first launch loads default city, displays AQI, and saves to local storage',
      (tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final storageService = StorageService();
        final client = MockClient((request) async {
          expect(request.url.path, '/feed/Jakarta/');
          return _waqiOkResponse(cityName: 'Jakarta, ID', aqi: 38);
        });
        final apiService = AirQualityService(client: client, token: 'test');

        await tester.pumpWidget(
          UdaraKitaApp(
            airQualityService: apiService,
            storageService: storageService,
            defaultCityOverride: 'Jakarta',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AqiResultCard), findsOneWidget);
        expect(find.text('Jakarta, ID'), findsOneWidget);
        expect(find.text('38'), findsOneWidget);
        expect(find.text('Baik'), findsOneWidget);
        expect(find.text('9.2 µg'), findsOneWidget);
        expect(find.text('18.4 µg'), findsOneWidget);
        expect(find.text('24°C'), findsOneWidget);
        expect(await storageService.getLastCity(), 'Jakarta');
      },
    );

    testWidgets(
      'searching a new city fetches API and persists it as last city & history',
      (tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final storageService = StorageService();
        final client = MockClient((request) async {
          if (request.url.path == '/feed/Bandung/') {
            return _waqiOkResponse(cityName: 'Bandung, ID', aqi: 72);
          }
          return _waqiOkResponse(cityName: 'Jakarta, ID', aqi: 38);
        });
        final apiService = AirQualityService(client: client, token: 'test');

        await tester.pumpWidget(
          UdaraKitaApp(
            airQualityService: apiService,
            storageService: storageService,
            defaultCityOverride: 'Jakarta',
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Bandung');
        await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Bandung, ID'), findsOneWidget);
        expect(find.text('72'), findsOneWidget);
        expect(find.text('Sedang'), findsOneWidget);
        expect(await storageService.getLastCity(), 'Bandung');
        expect(await storageService.getSearchHistory(), ['Bandung', 'Jakarta']);
      },
    );

    testWidgets(
      'reopening app loads previously saved city from SharedPreferences',
      (tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          StorageService.lastCityKey: 'Yogyakarta',
          StorageService.searchHistoryKey: <String>['Yogyakarta', 'Bandung'],
        });
        final storageService = StorageService();
        final requestedPaths = <String>[];
        final client = MockClient((request) async {
          requestedPaths.add(request.url.path);
          return _waqiOkResponse(cityName: 'Yogyakarta, ID', aqi: 42);
        });
        final apiService = AirQualityService(client: client, token: 'test');

        await tester.pumpWidget(
          UdaraKitaApp(
            airQualityService: apiService,
            storageService: storageService,
            defaultCityOverride: 'Jakarta',
          ),
        );
        await tester.pumpAndSettle();

        expect(requestedPaths, ['/feed/Yogyakarta/']);
        expect(find.text('Yogyakarta, ID'), findsOneWidget);
        expect(find.text('42'), findsOneWidget);
      },
    );

    testWidgets(
      'shows Error state on Unknown station and recovers when Coba Lagi is tapped',
      (tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final storageService = StorageService();
        var attempt = 0;
        final client = MockClient((request) async {
          attempt++;
          if (attempt == 1) {
            return http.Response(
              jsonEncode({'status': 'error', 'data': 'Unknown station'}),
              200,
            );
          }
          return _waqiOkResponse(cityName: 'Jakarta, ID', aqi: 45);
        });
        final apiService = AirQualityService(client: client, token: 'test');

        await tester.pumpWidget(
          UdaraKitaApp(
            airQualityService: apiService,
            storageService: storageService,
            defaultCityOverride: 'Jakarta',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AqiErrorWidget), findsOneWidget);
        expect(find.text('Gagal Memuat Data'), findsOneWidget);
        expect(find.textContaining('tidak ditemukan'), findsOneWidget);

        await tester.tap(find.text('Coba Lagi'));
        await tester.pumpAndSettle();

        expect(attempt, 2);
        expect(find.byType(AqiResultCard), findsOneWidget);
        expect(find.text('Jakarta, ID'), findsOneWidget);
        expect(find.text('45'), findsOneWidget);
      },
    );
  });
}
