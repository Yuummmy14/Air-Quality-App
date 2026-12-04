import 'package:airquality/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late StorageService storageService;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    storageService = StorageService();
  });

  group('StorageService', () {
    test('returns null and default fallback when storage is empty', () async {
      expect(await storageService.getLastCity(), isNull);
      expect(
        await storageService.getLastCityOrDefault(),
        StorageService.defaultCity,
      );
      expect(
        await storageService.getLastCityOrDefault(fallback: 'Bandung'),
        'Bandung',
      );
      expect(await storageService.getSearchHistory(), isEmpty);
    });

    test('saveLastCity persists last city and adds it to search history',
        () async {
      await storageService.saveLastCity('Bandung');

      expect(await storageService.getLastCity(), 'Bandung');
      expect(await storageService.getLastCityOrDefault(), 'Bandung');
      expect(await storageService.getSearchHistory(), ['Bandung']);
    });

    test('trims whitespace and ignores empty or blank city names', () async {
      await storageService.saveLastCity('  Surabaya  ');
      await storageService.saveLastCity('   ');

      expect(await storageService.getLastCity(), 'Surabaya');
      expect(await storageService.getSearchHistory(), ['Surabaya']);
    });

    test('deduplicates search history case-insensitively with newest first',
        () async {
      await storageService.saveLastCity('Jakarta');
      await storageService.saveLastCity('Bandung');
      await storageService.saveLastCity('jakarta');

      expect(await storageService.getLastCity(), 'jakarta');
      expect(await storageService.getSearchHistory(), ['jakarta', 'Bandung']);
    });

    test('enforces maxHistoryItems limit', () async {
      for (var i = 1; i <= 10; i++) {
        await storageService.saveLastCity('Kota $i');
      }

      final history = await storageService.getSearchHistory();
      expect(history.length, StorageService.maxHistoryItems);
      expect(history.first, 'Kota 10');
      expect(history.last, 'Kota 3');
    });

    test('removeCityFromHistory removes matching city case-insensitively',
        () async {
      await storageService.saveLastCity('Jakarta');
      await storageService.saveLastCity('Bandung');
      await storageService.saveLastCity('Medan');

      await storageService.removeCityFromHistory('bandung');

      expect(await storageService.getSearchHistory(), ['Medan', 'Jakarta']);
    });

    test('clearSearchHistory and clearAll behave as expected', () async {
      await storageService.saveLastCity('Yogyakarta');
      await storageService.saveLastCity('Bali');

      await storageService.clearSearchHistory();
      expect(await storageService.getSearchHistory(), isEmpty);
      expect(await storageService.getLastCity(), 'Bali');

      await storageService.saveLastCity('Semarang');
      await storageService.clearAll();
      expect(await storageService.getLastCity(), isNull);
      expect(await storageService.getSearchHistory(), isEmpty);
    });
  });
}
