import 'dart:async';

import 'package:airquality/screens/home_screen.dart';
import 'package:airquality/widgets/aqi_display_data.dart';
import 'package:airquality/widgets/aqi_error_widget.dart';
import 'package:airquality/widgets/aqi_loading_widget.dart';
import 'package:airquality/widgets/aqi_result_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AqiDisplayData _sampleData({
  required String cityName,
  required int aqi,
}) {
  return AqiDisplayData(
    cityName: cityName,
    aqi: aqi,
    categoryLabel: 'Sedang',
    shortCategoryLabel: 'Sedang',
    healthAdvice: 'Kualitas udara dapat diterima.',
    categoryColor: const Color(0xFF733F00),
    categoryBackgroundColor: const Color(0xFFFFDBBE),
    categoryIcon: Icons.sentiment_satisfied_rounded,
    dominantPollutant: 'PM2.5',
    pm25: 27.8,
    pm10: 46.1,
    temperature: 31,
    updatedAt: '2026-12-04 12:00:00',
  );
}

void main() {
  group('UdaraKita HomeScreen FutureBuilder states', () {
    testWidgets('shows Loading first and transitions to Success result',
        (tester) async {
      final completer = Completer<AqiDisplayData>();
      String? savedCity;

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            onLoadInitialCity: () async => 'Jakarta',
            onFetchAirQuality: (_) => completer.future,
            onCitySearchSucceeded: (city) async {
              savedCity = city;
            },
          ),
        ),
      );

      await tester.pump();

      expect(find.text('UdaraKita'), findsOneWidget);
      expect(find.text('Pengecek Kualitas Udara'), findsOneWidget);
      expect(find.byType(AqiLoadingWidget), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Memuat Data Udara...'), findsOneWidget);

      completer.complete(_sampleData(cityName: 'Jakarta, ID', aqi: 84));
      await tester.pumpAndSettle();

      expect(find.byType(AqiResultCard), findsOneWidget);
      expect(find.text('Jakarta, ID'), findsOneWidget);
      expect(find.text('84'), findsOneWidget);
      expect(find.text('AQI US'), findsOneWidget);
      expect(find.text('Sedang'), findsOneWidget);
      expect(find.text('Kualitas udara dapat diterima.'), findsOneWidget);
      expect(find.text('PM2.5'), findsOneWidget);
      expect(find.text('PM10'), findsOneWidget);
      expect(find.text('Suhu'), findsOneWidget);
      expect(find.text('Indeks Standar'), findsOneWidget);
      expect(savedCity, 'Jakarta');
    });

    testWidgets('shows Error state and retries successfully on Coba Lagi',
        (tester) async {
      var attempt = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            onLoadInitialCity: () async => 'Bandung',
            onFetchAirQuality: (city) async {
              attempt++;
              if (attempt == 1) {
                throw Exception('Tidak ada koneksi internet.');
              }
              return _sampleData(cityName: 'Bandung, ID', aqi: 38);
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(AqiErrorWidget), findsOneWidget);
      expect(find.text('Gagal Memuat Data'), findsOneWidget);
      expect(find.text('Koneksi API bermasalah'), findsOneWidget);
      expect(find.text('Tidak ada koneksi internet.'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(attempt, 2);
      expect(find.byType(AqiResultCard), findsOneWidget);
      expect(find.text('38'), findsOneWidget);
    });

    testWidgets('searches new city from search bar and history chip',
        (tester) async {
      final fetchedCities = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            onLoadInitialCity: () async => 'Jakarta',
            onLoadSearchHistory: () async => ['Surabaya', 'Jakarta'],
            onFetchAirQuality: (city) async {
              fetchedCities.add(city);
              return _sampleData(cityName: city, aqi: 60);
            },
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(fetchedCities, ['Jakarta']);

      await tester.enterText(find.byType(TextField), 'Medan');
      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pumpAndSettle();

      expect(fetchedCities, ['Jakarta', 'Medan']);
      expect(find.text('Medan'), findsWidgets);

      await tester.tap(find.text('Surabaya'));
      await tester.pumpAndSettle();

      expect(fetchedCities, ['Jakarta', 'Medan', 'Surabaya']);
    });

    testWidgets('footer state switcher previews Loading, Error, and Success',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            onLoadInitialCity: () async => 'Bandung',
            onFetchAirQuality: (city) async =>
                _sampleData(cityName: 'Bandung, ID', aqi: 38),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(AqiResultCard), findsOneWidget);

      await tester.ensureVisible(find.text('Loading'));
      await tester.tap(find.text('Loading'));
      await tester.pump();
      expect(find.byType(AqiLoadingWidget), findsOneWidget);

      await tester.ensureVisible(find.text('Error'));
      await tester.tap(find.text('Error'));
      await tester.pump();
      expect(find.byType(AqiErrorWidget), findsOneWidget);

      await tester.ensureVisible(find.text('Success'));
      await tester.tap(find.text('Success'));
      await tester.pump();
      expect(find.byType(AqiResultCard), findsOneWidget);
    });
  });
}
