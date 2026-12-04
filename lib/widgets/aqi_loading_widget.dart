import 'package:flutter/material.dart';

/// Tampilan state *Loading* saat `FutureBuilder` menunggu respons server.
class AqiLoadingWidget extends StatelessWidget {
  const AqiLoadingWidget({
    super.key,
    this.cityName,
  });

  final String? cityName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasCity = cityName != null && cityName!.trim().isNotEmpty;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 44,
              height: 44,
              child: CircularProgressIndicator(strokeWidth: 3.5),
            ),
            const SizedBox(height: 20),
            Text(
              'Memuat data kualitas udara...',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              hasCity
                  ? 'Mengambil indeks AQI untuk ${cityName!.trim()}...'
                  : 'Menghubungi server WAQI...',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
