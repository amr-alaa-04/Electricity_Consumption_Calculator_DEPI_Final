import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/reading_record.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ReadingHistoryEntryDetails extends StatelessWidget {
  const ReadingHistoryEntryDetails({
    required this.record,
    required this.l10n,
    required this.formattedPreviousReading,
    super.key,
  });

  final ReadingRecord record;
  final AppLocalizations l10n;
  final String formattedPreviousReading;

  @override
  Widget build(BuildContext context) {
    final materialL10n = MaterialLocalizations.of(context);
    final rows = <Widget>[
      _DetailRow(
        label: l10n.readingHistoryPreviousReadingLabel,
        value: l10n.readingHistoryPreviousReadingValueTemplate(
          formattedPreviousReading,
          l10n.homeEnergyUnit,
          materialL10n.formatMediumDate(record.previousReadingDate),
        ),
      ),
    ];

    if (record.averageDailyConsumptionKwh != null) {
      rows.add(
        _DetailRow(
          label: l10n.readingHistoryDailyAverageLabel,
          value: l10n.readingHistoryDailyAverageTemplate(
            record.averageDailyConsumptionKwh!.toStringAsFixed(1),
            l10n.homeEnergyUnit,
          ),
          valueColor: AppColorPalette.of(context).secondary,
        ),
      );
    }
    if (record.additionalFeesEgp != null) {
      rows.add(
        _DetailRow(
          label: l10n.readingHistoryFeesLabel,
          value: l10n.readingHistoryFeesTemplate(
            record.additionalFeesEgp!.toStringAsFixed(2),
            l10n.homeCurrency,
          ),
        ),
      );
    }
    if (record.ocrConfidencePercent != null) {
      rows.add(
        _DetailRow(
          label: l10n.readingHistoryAccuracyLabel,
          value: l10n.readingHistoryOcrVerifiedTemplate(
            record.ocrConfidencePercent!.toStringAsFixed(1),
          ),
          valueColor: AppColorPalette.of(context).secondary,
          valueIcon: Icons.verified_outlined,
        ),
      );
    }
    if (record.consumptionDecreasePercent != null) {
      rows.add(
        _DetailRow(
          label: l10n.readingHistoryConsumptionEfficiencyLabel,
          value: l10n.readingHistoryConsumptionDecreaseTemplate(
            record.consumptionDecreasePercent!.toStringAsFixed(1),
          ),
          valueColor: AppColorPalette.of(context).secondary,
        ),
      );
    }
    if (record.comparisonNote case final note?) {
      rows.add(
        _DetailRow(
          label: l10n.readingHistorySummerPeakLabel,
          value: note,
          valueColor: AppColorPalette.of(context).onSurfaceVariant,
        ),
      );
    }

    return Container(
      key: const ValueKey('reading-history-expanded-details'),
      padding: const EdgeInsets.all(AppSpacing.small),
      decoration: BoxDecoration(
        color: AppColorPalette.of(context).surfaceContainerLow,
        borderRadius: BorderRadius.all(AppShapeTokens.medium),
      ),
      child: Column(
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            if (index > 0) const SizedBox(height: AppSpacing.small),
            rows[index],
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.valueIcon,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final IconData? valueIcon;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Text(
          label,
          style: AppTypography.textTheme.labelSmall?.copyWith(
            color: AppColorPalette.of(context).onSurfaceVariant,
          ),
        ),
      ),
      const SizedBox(width: AppSpacing.small),
      Flexible(
        child: Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.micro,
          children: [
            if (valueIcon != null) Icon(valueIcon, size: 14, color: valueColor),
            Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: valueColor ?? AppColorPalette.of(context).onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
