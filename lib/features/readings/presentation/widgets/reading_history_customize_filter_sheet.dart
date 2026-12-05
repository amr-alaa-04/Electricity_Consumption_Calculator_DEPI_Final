import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'reading_history_filters.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ReadingHistoryCustomizeFilterSheet extends StatelessWidget {
  const ReadingHistoryCustomizeFilterSheet({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.medium,
        0,
        AppSpacing.medium,
        AppSpacing.medium,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.readingHistoryCustomizeSheetTitle,
            style: AppTypography.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.micro),
          Text(
            l10n.readingHistoryCustomizeSheetDescription,
            style: AppTypography.textTheme.bodySmall?.copyWith(
              color: AppColorPalette.of(context).onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          _CustomizeOption(
            icon: Icons.filter_alt_off_outlined,
            title: l10n.readingHistoryClearFilters,
            value: ReadingHistoryFilterKind.all,
          ),
          _CustomizeOption(
            icon: Icons.electric_meter_outlined,
            title: l10n.readingHistoryCustomizeMeterOption,
            value: ReadingHistoryFilterKind.meter,
          ),
          _CustomizeOption(
            icon: Icons.calendar_month_outlined,
            title: l10n.readingHistoryCustomizePeriodOption,
            value: ReadingHistoryFilterKind.period,
          ),
        ],
      ),
    ),
  );
}

class _CustomizeOption extends StatelessWidget {
  const _CustomizeOption({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final ReadingHistoryFilterKind value;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: AppColorPalette.of(context).secondary),
    title: Text(title),
    onTap: () => Navigator.of(context).pop(value),
  );
}
