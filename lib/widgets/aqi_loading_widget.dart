import 'package:flutter/material.dart';

import 'udara_kita_palette.dart';

/// Tampilan state *Loading* saat `FutureBuilder` menunggu respons server.
class AqiLoadingWidget extends StatelessWidget {
  const AqiLoadingWidget({
    super.key,
    this.cityName,
  });

  final String? cityName;

  @override
  Widget build(BuildContext context) {
    final trimmedCity = cityName?.trim() ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: UdaraKitaPalette.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: UdaraKitaPalette.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: UdaraKitaPalette.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: UdaraKitaPalette.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Memuat Data Udara...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: UdaraKitaPalette.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            trimmedCity.isNotEmpty
                ? 'Menghubungi REST API untuk mengambil indeks AQI $trimmedCity...'
                : 'Menghubungi REST API untuk mengambil indeks AQI terbaru.',
            style: const TextStyle(
              fontSize: 14,
              color: UdaraKitaPalette.onSurfaceVariant,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
