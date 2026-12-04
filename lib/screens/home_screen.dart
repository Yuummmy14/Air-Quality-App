import 'package:flutter/material.dart';

import '../widgets/aqi_display_data.dart';
import '../widgets/aqi_error_widget.dart';
import '../widgets/aqi_loading_widget.dart';
import '../widgets/aqi_result_card.dart';
import '../widgets/city_search_bar.dart';
import '../widgets/udara_kita_palette.dart';

enum _PreviewState { loading, error }

/// Halaman utama UdaraKita yang menggunakan [FutureBuilder] untuk menangani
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
  _PreviewState? _previewOverride;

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
      _previewOverride = null;
      _currentCity = normalizedCity;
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
      backgroundColor: UdaraKitaPalette.surface,
      body: SafeArea(
        child: RefreshIndicator(
          color: UdaraKitaPalette.primary,
          onRefresh: _refreshCurrentCity,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: FutureBuilder<AqiDisplayData>(
                  future: _airQualityFuture,
                  builder: (context, snapshot) {
                    final activeMode = _resolveActiveMode(snapshot);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _UdaraKitaHeader(
                          isLoading: _isLoading,
                          onRefresh: _currentCity.isEmpty
                              ? null
                              : () => _searchCity(_currentCity),
                        ),
                        const SizedBox(height: 24),
                        CitySearchBar(
                          controller: _searchController,
                          onSubmitted: _searchCity,
                          isLoading: _isLoading,
                          searchHistory: _searchHistory,
                          onHistorySelected: _searchCity,
                          onHistoryDeleted: _handleRemoveHistory,
                          onClearHistory: _handleClearHistory,
                        ),
                        const SizedBox(height: 24),
                        _buildMainState(snapshot),
                        const SizedBox(height: 24),
                        _StatePreviewFooter(
                          activeMode: activeMode,
                          onSelectSuccess: () {
                            setState(() {
                              _previewOverride = null;
                            });
                          },
                          onSelectLoading: () {
                            setState(() {
                              _previewOverride = _PreviewState.loading;
                            });
                          },
                          onSelectError: () {
                            setState(() {
                              _previewOverride = _PreviewState.error;
                            });
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _resolveActiveMode(AsyncSnapshot<AqiDisplayData> snapshot) {
    if (_previewOverride == _PreviewState.loading) return 'loading';
    if (_previewOverride == _PreviewState.error) return 'error';
    if (_airQualityFuture == null ||
        snapshot.connectionState == ConnectionState.waiting) {
      return 'loading';
    }
    if (snapshot.hasError) return 'error';
    return 'success';
  }

  Widget _buildMainState(AsyncSnapshot<AqiDisplayData> snapshot) {
    if (_previewOverride == _PreviewState.loading) {
      return AqiLoadingWidget(cityName: _currentCity);
    }

    if (_previewOverride == _PreviewState.error) {
      return AqiErrorWidget(
        message:
            'Tidak dapat mengambil data kualitas udara. Pastikan nama kota benar dan koneksi internet Anda aktif.',
        onRetry: () => _searchCity(_currentCity),
      );
    }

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
  }
}

class _UdaraKitaHeader extends StatelessWidget {
  const _UdaraKitaHeader({
    required this.isLoading,
    required this.onRefresh,
  });

  final bool isLoading;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: UdaraKitaPalette.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.air_rounded,
                size: 22,
                color: UdaraKitaPalette.onPrimary,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'UdaraKita',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: UdaraKitaPalette.onSurface,
                  ),
                ),
                Text(
                  'Pengecek Kualitas Udara',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: UdaraKitaPalette.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(
          width: 40,
          height: 40,
          child: IconButton(
            tooltip: 'Segarkan data AQI',
            onPressed: isLoading ? null : onRefresh,
            style: IconButton.styleFrom(
              backgroundColor: UdaraKitaPalette.surfaceContainerLowest,
              foregroundColor: UdaraKitaPalette.primary,
              shape: const CircleBorder(
                side: BorderSide(color: UdaraKitaPalette.outlineVariant),
              ),
            ),
            icon: const Icon(Icons.refresh_rounded, size: 20),
          ),
        ),
      ],
    );
  }
}

class _StatePreviewFooter extends StatelessWidget {
  const _StatePreviewFooter({
    required this.activeMode,
    required this.onSelectSuccess,
    required this.onSelectLoading,
    required this.onSelectError,
  });

  final String activeMode;
  final VoidCallback onSelectSuccess;
  final VoidCallback onSelectLoading;
  final VoidCallback onSelectError;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: UdaraKitaPalette.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Simulasi State FutureBuilder:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: UdaraKitaPalette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StateButton(
                label: 'Success',
                active: activeMode == 'success',
                onTap: onSelectSuccess,
              ),
              _StateButton(
                label: 'Loading',
                active: activeMode == 'loading',
                onTap: onSelectLoading,
              ),
              _StateButton(
                label: 'Error',
                active: activeMode == 'error',
                onTap: onSelectError,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StateButton extends StatelessWidget {
  const _StateButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active
          ? UdaraKitaPalette.primary
          : UdaraKitaPalette.surfaceContainerLowest,
      shape: StadiumBorder(
        side: active
            ? BorderSide.none
            : const BorderSide(color: UdaraKitaPalette.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: active
                  ? UdaraKitaPalette.onPrimary
                  : UdaraKitaPalette.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
