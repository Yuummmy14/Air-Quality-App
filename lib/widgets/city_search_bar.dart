import 'package:flutter/material.dart';

/// Widget kolom pencarian nama kota beserta chip riwayat pencarian singkat.
class CitySearchBar extends StatelessWidget {
  const CitySearchBar({
    super.key,
    required this.controller,
    required this.onSubmitted,
    this.isLoading = false,
    this.searchHistory = const <String>[],
    this.onHistorySelected,
    this.onHistoryDeleted,
    this.onClearHistory,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final bool isLoading;
  final List<String> searchHistory;
  final ValueChanged<String>? onHistorySelected;
  final ValueChanged<String>? onHistoryDeleted;
  final VoidCallback? onClearHistory;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.search,
                onSubmitted: isLoading ? null : onSubmitted,
                decoration: InputDecoration(
                  hintText: 'Cari kota (mis. Jakarta, Bandung)...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, _) {
                      if (value.text.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return IconButton(
                        tooltip: 'Bersihkan teks',
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: isLoading ? null : controller.clear,
                      );
                    },
                  ),
                  filled: true,
                  fillColor: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.45,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: colorScheme.outlineVariant,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: colorScheme.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton(
              onPressed: isLoading ? null : () => onSubmitted(controller.text),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Cari'),
            ),
          ],
        ),
        if (searchHistory.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Riwayat Pencarian',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              if (onClearHistory != null)
                TextButton(
                  onPressed: isLoading ? null : onClearHistory,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Hapus Semua'),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: searchHistory.map((city) {
              return InputChip(
                label: Text(city),
                avatar: const Icon(Icons.history_rounded, size: 16),
                onPressed: isLoading || onHistorySelected == null
                    ? null
                    : () => onHistorySelected!(city),
                onDeleted: isLoading || onHistoryDeleted == null
                    ? null
                    : () => onHistoryDeleted!(city),
                deleteButtonTooltipMessage: 'Hapus dari riwayat',
                visualDensity: VisualDensity.compact,
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}
