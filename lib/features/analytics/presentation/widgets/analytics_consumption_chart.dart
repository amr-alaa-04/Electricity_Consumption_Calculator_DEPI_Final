import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/daily_consumption_point.dart';

class AnalyticsConsumptionChart extends StatelessWidget {
  const AnalyticsConsumptionChart({
    required this.l10n,
    required this.dailyPoints,
    super.key,
  });

  final AppLocalizations l10n;
  final List<DailyConsumptionPoint> dailyPoints;

  @override
  Widget build(BuildContext context) {
    final peakPoint = _peakPoint;

    return AppSurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.medium),
      borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.analyticsChartTitle,
            style: AppTypography.textTheme.headlineSmall?.copyWith(
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.micro),
          Text(
            l10n.analyticsChartSubtitle,
            style: AppTypography.textTheme.bodySmall?.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
          _PeriodSegments(l10n: l10n),
          if (peakPoint != null) ...[
            const SizedBox(height: AppSpacing.medium),
            _PeakCallout(l10n: l10n, point: peakPoint),
          ],
          const SizedBox(height: AppSpacing.medium),
          if (dailyPoints.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.large),
              child: Text(
                l10n.analyticsNoDailyData,
                textAlign: TextAlign.center,
                style: AppTypography.textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            )
          else
            _DailyBars(l10n: l10n, points: dailyPoints),
          const SizedBox(height: AppSpacing.small),
          const Divider(height: 1, color: AppColors.outlineVariant),
          const SizedBox(height: AppSpacing.small),
          _ChartLegend(l10n: l10n),
        ],
      ),
    );
  }

  DailyConsumptionPoint? get _peakPoint {
    for (final point in dailyPoints) {
      if (point.isHighlightedPeak) return point;
    }
    return null;
  }
}

class _PeriodSegments extends StatelessWidget {
  const _PeriodSegments({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surfaceContainer,
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.micro),
      child: Row(
        children: [
          Expanded(
            child: _PeriodSegment(
              semanticsKey: const ValueKey('analytics-period-daily'),
              label: l10n.analyticsPeriodDaily,
              selected: true,
              enabled: false,
            ),
          ),
          Expanded(
            child: Tooltip(
              message: l10n.analyticsMonthlyUnavailable,
              child: _PeriodSegment(
                semanticsKey: const ValueKey('analytics-period-monthly'),
                label: l10n.analyticsPeriodMonthly,
                selected: false,
                enabled: false,
              ),
            ),
          ),
          Expanded(
            child: Tooltip(
              message: l10n.analyticsCompareUnavailable,
              child: _PeriodSegment(
                semanticsKey: const ValueKey('analytics-period-compare'),
                label: l10n.analyticsPeriodCompare,
                selected: false,
                enabled: false,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _PeriodSegment extends StatelessWidget {
  const _PeriodSegment({
    required this.semanticsKey,
    required this.label,
    required this.selected,
    required this.enabled,
  });

  final Key semanticsKey;
  final String label;
  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Semantics(
    key: semanticsKey,
    button: true,
    enabled: enabled,
    selected: selected,
    label: label,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      constraints: const BoxConstraints(minHeight: 34),
      decoration: BoxDecoration(
        color: selected ? AppColors.surfaceContainerLowest : Colors.transparent,
        borderRadius: const BorderRadius.all(AppShapeTokens.standard),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: AppColors.onSurface.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.small),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: AppTypography.textTheme.labelSmall?.copyWith(
            color: selected ? AppColors.primary : AppColors.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    ),
  );
}

class _PeakCallout extends StatelessWidget {
  const _PeakCallout({required this.l10n, required this.point});

  final AppLocalizations l10n;
  final DailyConsumptionPoint point;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro / 2),
    decoration: BoxDecoration(
      color: AppColors.surfaceContainerHigh.withValues(alpha: 0.6),
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
      border: Border.all(color: AppColors.secondary.withValues(alpha: 0.2)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.priority_high, color: AppColors.error, size: 18),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: l10n.analyticsPeakPrefix),
                TextSpan(
                  text: point.consumptionKwh.toStringAsFixed(1),
                  style: const TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: l10n.analyticsPeakSuffixTemplate(
                    _weekdayLabel(l10n, point.weekday),
                    l10n.analyticsKwhUnit,
                  ),
                ),
              ],
            ),
            style: AppTypography.textTheme.labelMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    ),
  );
}

class _DailyBars extends StatelessWidget {
  const _DailyBars({required this.l10n, required this.points});

  final AppLocalizations l10n;
  final List<DailyConsumptionPoint> points;

  @override
  Widget build(BuildContext context) {
    final maxValue = points.map((point) => point.consumptionKwh).reduce((a, b) => a > b ? a : b);
    final scaleMaximum = maxValue == 0 ? 1 : maxValue / 0.92;

    return Column(
      children: [
        SizedBox(
          height: 158,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var index = 0; index < points.length; index++) ...[
                if (index > 0) const SizedBox(width: AppSpacing.small),
                Expanded(
                  child: _DailyBar(
                    l10n: l10n,
                    point: points[index],
                    barHeight: maxValue == 0
                        ? 0
                        : 100 * points[index].consumptionKwh / scaleMaximum,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        const Divider(height: 1, color: AppColors.outlineVariant),
      ],
    );
  }
}

class _DailyBar extends StatelessWidget {
  const _DailyBar({
    required this.l10n,
    required this.point,
    required this.barHeight,
  });

  final AppLocalizations l10n;
  final DailyConsumptionPoint point;
  final double barHeight;

  @override
  Widget build(BuildContext context) {
    final color = switch (point.band) {
      AnalyticsConsumptionBand.peak => AppColors.primaryContainer,
      AnalyticsConsumptionBand.moderate => AppColors.secondaryContainer,
      AnalyticsConsumptionBand.economical => AppColors.surfaceContainer,
    };
    final label = _weekdayLabel(l10n, point.weekday);
    final reading = point.consumptionKwh.toStringAsFixed(1);

    return Semantics(
      label: l10n.analyticsChartPointTemplate(label, reading),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            reading,
            key: ValueKey('analytics-consumption-value-${point.weekday.name}'),
            maxLines: 1,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: point.isHighlightedPeak ? AppColors.onPrimary : AppColors.onSurfaceVariant,
              fontWeight: point.isHighlightedPeak ? FontWeight.w700 : FontWeight.w400,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: AppSpacing.micro),
          SizedBox(
            height: 100,
            width: double.infinity,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                key: ValueKey('analytics-chart-bar-${point.weekday.name}'),
                height: barHeight,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.vertical(
                    top: AppShapeTokens.standard,
                  ),
                ),
                child: point.isHighlightedPeak
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.3),
                          borderRadius: const BorderRadius.vertical(
                            top: AppShapeTokens.standard,
                          ),
                        ),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.micro),
          SizedBox(
            height: 26,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: point.isHighlightedPeak ? AppColors.primary : AppColors.onSurfaceVariant,
                  fontWeight: point.isHighlightedPeak ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    runAlignment: WrapAlignment.center,
    spacing: AppSpacing.small,
    runSpacing: AppSpacing.small,
    children: [
      _LegendItem(
        color: AppColors.primaryContainer,
        label: l10n.analyticsLegendPeak,
      ),
      _LegendItem(
        color: AppColors.secondaryContainer,
        label: l10n.analyticsLegendModerate,
      ),
      _LegendItem(
        color: AppColors.surfaceContainer,
        label: l10n.analyticsLegendEconomical,
      ),
    ],
  );
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: AppSpacing.micro),
      Text(
        label,
        style: AppTypography.textTheme.bodySmall?.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
      ),
    ],
  );
}

String _weekdayLabel(AppLocalizations l10n, AnalyticsWeekday weekday) => switch (weekday) {
  AnalyticsWeekday.saturday => l10n.analyticsWeekdaySaturday,
  AnalyticsWeekday.sunday => l10n.analyticsWeekdaySunday,
  AnalyticsWeekday.monday => l10n.analyticsWeekdayMonday,
  AnalyticsWeekday.tuesday => l10n.analyticsWeekdayTuesday,
  AnalyticsWeekday.wednesday => l10n.analyticsWeekdayWednesday,
  AnalyticsWeekday.thursday => l10n.analyticsWeekdayThursday,
  AnalyticsWeekday.friday => l10n.analyticsWeekdayFriday,
};
