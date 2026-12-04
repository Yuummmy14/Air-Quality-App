import 'package:flutter/material.dart';

import '../widgets/aqi_display_data.dart';
import '../widgets/aqi_error_widget.dart';
import '../widgets/aqi_loading_widget.dart';
import '../widgets/aqi_result_card.dart';
import '../widgets/city_search_bar.dart';

/// Halaman utama aplikasi yang menggunakan [FutureBuilder] untuk menangani
/// state *Loading*, *Success*, dan *Error* secara asinkron.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onFetchAirQuality,
    this.onLoadInitialCity,
    this.onLoadSearchHistory,
    this.onCitySearchSucceeded,
    this.onRemoveHistoryCity,
    this.onClearHistory,
    this.initialFallbackCity = 'Jakarta',
  });

  final Future<AqiDisplayData> Function(String city) onFetchAirQuality;
  final Future<String> Function()? onLoadInitialCity;
  final Future<List<String>> Function()? onLoadSearchHistory;
  final Future<void> Function(String city)? onCitySearchSucceeded;
  final Future<void> Function(String city)? onRemoveHistoryCity;
  final Future<void> Function()? onClearHistory;
  final String initialFallbackCity;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  Future<AqiDisplayData>? _airQualityFuture;
  String _currentCity = '';
  List<String> _searchHistory = const <String>[];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    final initialCity =
        (await widget.onLoadInitialCity?.call())?.trim() ?? '';
    final history = await widget.onLoadSearchHistory?.call() ?? const <String>[];

    if (!mounted) return;
    setState(() {
      _searchHistory = history;
    });

    final cityToLoad =
        initialCity.isNotEmpty ? initialCity : widget.initialFallbackCity;
    _searchCity(cityToLoad);
  }

  void _searchCity(String rawCity) {
    final normalizedCity = rawCity.trim();
    if (normalizedCity.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan nama kota terlebih dahulu.'),
        ),
      );
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      _currentCity = normalizedCity;
      _searchController.text = normalizedCity;
      _isLoading = true;
      _airQualityFuture = _loadCityData(normalizedCity)..ignore();
    });
  }

  Future<AqiDisplayData> _loadCityData(String city) async {
    try {
      final result = await widget.onFetchAirQuality(city);
      await widget.onCitySearchSucceeded?.call(city);
      final updatedHistory = await widget.onLoadSearchHistory?.call();
      if (mounted && updatedHistory != null) {
        setState(() {
          _searchHistory = updatedHistory;
        });
      }
      return result;
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _refreshCurrentCity() async {
    if (_currentCity.isEmpty) return;
    _searchCity(_currentCity);
    try {
      await _airQualityFuture;
    } catch (_) {
      // Error sudah ditangani oleh FutureBuilder di UI.
    }
  }

  Future<void> _handleRemoveHistory(String city) async {
    await widget.onRemoveHistoryCity?.call(city);
    final updatedHistory = await widget.onLoadSearchHistory?.call();
    if (!mounted || updatedHistory == null) return;
    setState(() {
      _searchHistory = updatedHistory;
    });
  }

  Future<void> _handleClearHistory() async {
    await widget.onClearHistory?.call();
    if (!mounted) return;
    setState(() {
      _searchHistory = const <String>[];
    });
  }

  String _formatErrorMessage(Object? error) {
    final raw = error?.toString().trim() ?? '';
    if (raw.isEmpty) {
      return 'Terjadi kesalahan saat mengambil data.';
    }
    if (raw.startsWith('Exception: ')) {
      return raw.substring('Exception: '.length);
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.air_rounded),
            SizedBox(width: 8),
            Text('Air Quality App'),
          ],
        ),
        actions: [
          if (_currentCity.isNotEmpty)
            IconButton(
              tooltip: 'Muat ulang',
              onPressed: _isLoading ? null : () => _searchCity(_currentCity),
              icon: const Icon(Icons.refresh_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshCurrentCity,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CitySearchBar(
                      controller: _searchController,
                      onSubmitted: _searchCity,
                      isLoading: _isLoading,
                      searchHistory: _searchHistory,
                      onHistorySelected: _searchCity,
                      onHistoryDeleted: _handleRemoveHistory,
                      onClearHistory: _handleClearHistory,
                    ),
                    const SizedBox(height: 20),
                    FutureBuilder<AqiDisplayData>(
                      future: _airQualityFuture,
                      builder: (context, snapshot) {
                        if (_airQualityFuture == null ||
                            snapshot.connectionState == ConnectionState.waiting) {
                          return AqiLoadingWidget(cityName: _currentCity);
                        }

                        if (snapshot.hasError) {
                          return AqiErrorWidget(
                            message: _formatErrorMessage(snapshot.error),
                            onRetry: () => _searchCity(_currentCity),
                          );
                        }

                        if (snapshot.hasData) {
                          return AqiResultCard(
                            data: snapshot.data!,
                            onRefresh: () => _searchCity(_currentCity),
                          );
                        }

                        return AqiLoadingWidget(cityName: _currentCity);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
