import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

enum ReadingHistoryFilterKind { all, meter, period }

class ReadingHistoryFilters extends StatelessWidget {
  const ReadingHistoryFilters({
    required this.l10n,
    required this.totalReadingCount,
    required this.selectedFilter,
    required this.selectedBillingCycle,
    required this.onAllSelected,
    required this.onMeterSelected,
    required this.onPeriodSelected,
    required this.onCustomizePressed,
    super.key,
  });

  final AppLocalizations l10n;
  final int totalReadingCount;
  final ReadingHistoryFilterKind selectedFilter;
  final String? selectedBillingCycle;
  final VoidCallback onAllSelected;
  final VoidCallback onMeterSelected;
  final VoidCallback onPeriodSelected;
  final VoidCallback onCustomizePressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              l10n.readingHistoryFilterTitle,
              style: AppTypography.textTheme.labelMedium?.copyWith(
                color: AppColorPalette.of(context).onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton.icon(
            key: const ValueKey('reading-history-customize'),
            onPressed: onCustomizePressed,
            icon: const Icon(Icons.tune, size: 18),
            label: Text(l10n.readingHistoryCustomize),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).brightness == Brightness.dark
                  ? AppColorPalette.of(context).buttonOutlinedForeground
                  : AppColorPalette.of(context).secondary,
              textStyle: AppTypography.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.small),
              minimumSize: const Size(0, 40),
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.micro),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.micro),
        child: Row(
          children: [
            _HistoryFilterChip(
              key: const ValueKey('reading-history-filter-all'),
              label: l10n.readingHistoryAllFilterTemplate(totalReadingCount),
              selected: selectedFilter == ReadingHistoryFilterKind.all,
              onSelected: onAllSelected,
            ),
            const SizedBox(width: AppSpacing.small),
            _HistoryFilterChip(
              key: const ValueKey('reading-history-filter-meter'),
              label: l10n.readingHistoryMeterFilter,
              selected: selectedFilter == ReadingHistoryFilterKind.meter,
              onSelected: onMeterSelected,
            ),
            const SizedBox(width: AppSpacing.small),
            _HistoryFilterChip(
              key: const ValueKey('reading-history-filter-period'),
              label: selectedBillingCycle == null
                  ? l10n.readingHistoryPeriodFilter
                  : l10n.readingHistorySelectedPeriodTemplate(
                      selectedBillingCycle!,
                    ),
              selected: selectedFilter == ReadingHistoryFilterKind.period,
              icon: Icons.calendar_month_outlined,
              trailingIcon: Icons.expand_more,
              onSelected: onPeriodSelected,
            ),
          ],
        ),
      ),
    ],
  );
}

class _HistoryFilterChip extends StatelessWidget {
  const _HistoryFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
    this.icon,
    this.trailingIcon,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) => FilterChip(
    selected: selected,
    showCheckmark: false,
    onSelected: (_) => onSelected(),
    backgroundColor: AppColorPalette.of(context).surfaceContainerLowest,
    selectedColor: AppColorPalette.of(context).secondaryContainer,
    side: BorderSide(
      color: selected
          ? AppColorPalette.of(context).secondaryContainer
          : AppColorPalette.of(context).outlineVariant,
    ),
    shape: const StadiumBorder(),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.small,
      vertical: AppSpacing.micro,
    ),
    labelStyle: AppTypography.textTheme.labelMedium?.copyWith(
      color: selected
          ? AppColorPalette.of(context).primary
          : AppColorPalette.of(context).onSurfaceVariant,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
    ),
    label: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: AppColorPalette.of(context).secondary),
          const SizedBox(width: AppSpacing.micro),
        ],
        Text(label),
        if (trailingIcon != null) ...[
          const SizedBox(width: AppSpacing.micro),
          Icon(trailingIcon, size: 16, color: AppColorPalette.of(context).onSurfaceVariant),
        ],
      ],
    ),
  );
}
