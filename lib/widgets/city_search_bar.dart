import 'package:flutter/material.dart';

import 'udara_kita_palette.dart';

/// Kolom pencarian kota bergaya pill (`searchbar-standard`) beserta chip
/// riwayat/kota cepat di bawahnya.
class CitySearchBar extends StatefulWidget {
  const CitySearchBar({
    super.key,
    required this.controller,
    required this.onSubmitted,
    this.isLoading = false,
    this.searchHistory = const <String>[],
    this.defaultQuickCities = const <String>[
      'Bandung',
      'Jakarta',
      'Yogyakarta',
      'Surabaya',
    ],
    this.onHistorySelected,
    this.onHistoryDeleted,
    this.onClearHistory,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final bool isLoading;
  final List<String> searchHistory;
  final List<String> defaultQuickCities;
  final ValueChanged<String>? onHistorySelected;
  final ValueChanged<String>? onHistoryDeleted;
  final VoidCallback? onClearHistory;

  @override
  State<CitySearchBar> createState() => _CitySearchBarState();
}

class _CitySearchBarState extends State<CitySearchBar> {
  final FocusNode _focusNode = FocusNode();
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!mounted) return;
    setState(() {
      _hasFocus = _focusNode.hasFocus;
    });
  }

  @override
  Widget build(BuildContext context) {
    final displayedCities = widget.searchHistory.isNotEmpty
        ? widget.searchHistory
        : widget.defaultQuickCities;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
          decoration: BoxDecoration(
            color: UdaraKitaPalette.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: _hasFocus
                  ? UdaraKitaPalette.primary
                  : UdaraKitaPalette.outlineVariant,
              width: _hasFocus ? 1.4 : 1.0,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.search_rounded,
                size: 20,
                color: UdaraKitaPalette.outline,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  textInputAction: TextInputAction.search,
                  onSubmitted: widget.isLoading ? null : widget.onSubmitted,
                  style: const TextStyle(
                    fontSize: 14,
                    color: UdaraKitaPalette.onSurface,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Cari kota (mis. Bandung, Jakarta)...',
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: UdaraKitaPalette.outline,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 36,
                height: 36,
                child: IconButton(
                  tooltip: 'Cari kota',
                  onPressed: widget.isLoading
                      ? null
                      : () => widget.onSubmitted(widget.controller.text),
                  style: IconButton.styleFrom(
                    backgroundColor: UdaraKitaPalette.primary,
                    foregroundColor: UdaraKitaPalette.onPrimary,
                    disabledBackgroundColor:
                        UdaraKitaPalette.primary.withValues(alpha: 0.5),
                    disabledForegroundColor: UdaraKitaPalette.onPrimary,
                    padding: EdgeInsets.zero,
                    shape: const CircleBorder(),
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Terakhir dicari',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: UdaraKitaPalette.onSurfaceVariant,
              ),
            ),
            Text(
              'Tersimpan lokal',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: UdaraKitaPalette.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List<Widget>.generate(displayedCities.length, (index) {
            final city = displayedCities[index];
            final isFirst = index == 0;
            return _CityChip(
              city: city,
              highlighted: isFirst,
              enabled: !widget.isLoading && widget.onHistorySelected != null,
              onTap: () => widget.onHistorySelected?.call(city),
            );
          }),
        ),
      ],
    );
  }
}

class _CityChip extends StatelessWidget {
  const _CityChip({
    required this.city,
    required this.highlighted,
    required this.enabled,
    required this.onTap,
  });

  final String city;
  final bool highlighted;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = highlighted
        ? UdaraKitaPalette.surfaceVariant
        : UdaraKitaPalette.surfaceContainerLowest;
    final textColor =
        highlighted ? UdaraKitaPalette.primary : UdaraKitaPalette.onSurface;

    return Material(
      color: backgroundColor,
      shape: StadiumBorder(
        side: highlighted
            ? BorderSide.none
            : const BorderSide(color: UdaraKitaPalette.outlineVariant),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (highlighted) ...[
                const Icon(
                  Icons.history_rounded,
                  size: 16,
                  color: UdaraKitaPalette.primary,
                ),
                const SizedBox(width: 4),
              ],
              Text(
                city,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
