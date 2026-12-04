import 'package:flutter/material.dart';

import 'aqi_display_data.dart';
import 'udara_kita_palette.dart';

/// Tampilan state *Success* bergaya UdaraKita: kartu AQI utama + grid 3
/// metrik (PM2.5, PM10, Suhu) + kartu Indeks Standar.
class AqiResultCard extends StatelessWidget {
  const AqiResultCard({
    super.key,
    required this.data,
    this.onRefresh,
  });

  final AqiDisplayData data;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final badgeLabel = data.shortCategoryLabel.trim().isNotEmpty
        ? data.shortCategoryLabel
        : data.categoryLabel;
    final updatedSubtitle = data.updatedAt.trim().isNotEmpty
        ? 'Diperbarui ${data.updatedAt} • WAQI API'
        : 'Diperbarui baru saja • WAQI API';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: UdaraKitaPalette.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: UdaraKitaPalette.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.cityName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: UdaraKitaPalette.onSurface,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          updatedSubtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: UdaraKitaPalette.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: data.categoryBackgroundColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badgeLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: data.categoryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${data.aqi}',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      color: data.categoryColor,
                      height: 1.1,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'AQI US',
                    style: TextStyle(
                      fontSize: 14,
                      color: UdaraKitaPalette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                data.healthAdvice,
                style: const TextStyle(
                  fontSize: 14,
                  color: UdaraKitaPalette.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.only(top: 16),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: UdaraKitaPalette.surfaceContainer),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _PollutantBox(
                        label: 'PM2.5',
                        value: data.pm25 != null
                            ? '${_formatNumber(data.pm25!)} µg'
                            : '-',
                        valueColor: UdaraKitaPalette.onSurface,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PollutantBox(
                        label: 'PM10',
                        value: data.pm10 != null
                            ? '${_formatNumber(data.pm10!)} µg'
                            : '-',
                        valueColor: UdaraKitaPalette.onSurface,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PollutantBox(
                        label: 'Suhu',
                        value: data.temperature != null
                            ? '${_formatNumber(data.temperature!)}°C'
                            : '-',
                        valueColor: UdaraKitaPalette.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: UdaraKitaPalette.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.eco_outlined,
                size: 22,
                color: UdaraKitaPalette.secondary,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Indeks Standar',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: UdaraKitaPalette.onSurface,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '0–50 Baik • 51–100 Sedang • 101+ Tidak Sehat',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: UdaraKitaPalette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _formatNumber(double value) {
    return value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);
  }
}

class _PollutantBox extends StatelessWidget {
  const _PollutantBox({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: UdaraKitaPalette.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: UdaraKitaPalette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
