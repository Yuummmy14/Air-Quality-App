import 'package:shared_preferences/shared_preferences.dart';

/// Service penyimpanan lokal menggunakan [SharedPreferences] untuk menyimpan
/// kota terakhir yang dicari serta daftar riwayat pencarian singkat.
class StorageService {
  StorageService({
    Future<SharedPreferences> Function()? preferencesProvider,
  }) : _preferencesProvider =
            preferencesProvider ?? SharedPreferences.getInstance;

  static const String defaultCity = 'Jakarta';
  static const String lastCityKey = 'last_searched_city';
  static const String searchHistoryKey = 'recent_searched_cities';
  static const int maxHistoryItems = 8;

  final Future<SharedPreferences> Function() _preferencesProvider;

  /// Menyimpan [city] sebagai kota terakhir dan menambahkannya ke urutan teratas
  /// riwayat pencarian (maksimal [maxHistoryItems], tanpa duplikat).
  Future<void> saveLastCity(String city) async {
    final normalizedCity = city.trim();
    if (normalizedCity.isEmpty) return;

    final prefs = await _preferencesProvider();
    await prefs.setString(lastCityKey, normalizedCity);

    final currentHistory = prefs.getStringList(searchHistoryKey) ?? <String>[];
    final updatedHistory = <String>[
      normalizedCity,
      ...currentHistory.where(
        (item) =>
            item.trim().isNotEmpty &&
            item.toLowerCase() != normalizedCity.toLowerCase(),
      ),
    ];

    if (updatedHistory.length > maxHistoryItems) {
      updatedHistory.removeRange(maxHistoryItems, updatedHistory.length);
    }

    await prefs.setStringList(searchHistoryKey, updatedHistory);
  }

  /// Mengambil nama kota terakhir yang dicari, atau `null` jika belum ada.
  Future<String?> getLastCity() async {
    final prefs = await _preferencesProvider();
    final stored = prefs.getString(lastCityKey)?.trim();
    if (stored == null || stored.isEmpty) return null;
    return stored;
  }

  /// Mengambil nama kota terakhir yang dicari, atau [fallback] jika masih kosong.
  Future<String> getLastCityOrDefault({String fallback = defaultCity}) async {
    return await getLastCity() ?? fallback;
  }

  /// Mengambil daftar riwayat pencarian terbaru (paling baru di index 0).
  Future<List<String>> getSearchHistory() async {
    final prefs = await _preferencesProvider();
    final rawList = prefs.getStringList(searchHistoryKey) ?? const <String>[];
    return rawList
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  /// Menghapus satu kota dari riwayat pencarian (case-insensitive).
  Future<void> removeCityFromHistory(String city) async {
    final normalizedCity = city.trim();
    if (normalizedCity.isEmpty) return;

    final prefs = await _preferencesProvider();
    final currentHistory = prefs.getStringList(searchHistoryKey) ?? <String>[];
    final updatedHistory = currentHistory
        .where(
          (item) => item.trim().toLowerCase() != normalizedCity.toLowerCase(),
        )
        .toList();

    await prefs.setStringList(searchHistoryKey, updatedHistory);
  }

  /// Menghapus seluruh daftar riwayat pencarian tanpa menghapus kota terakhir.
  Future<void> clearSearchHistory() async {
    final prefs = await _preferencesProvider();
    await prefs.remove(searchHistoryKey);
  }

  /// Menghapus kota terakhir dan seluruh riwayat pencarian.
  Future<void> clearAll() async {
    final prefs = await _preferencesProvider();
    await prefs.remove(lastCityKey);
    await prefs.remove(searchHistoryKey);
  }
}
