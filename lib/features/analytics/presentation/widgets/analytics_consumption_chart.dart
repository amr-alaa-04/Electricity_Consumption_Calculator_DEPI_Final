import 'package:dartx/dartx.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/daily_consumption_point.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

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
              color: AppColorPalette.of(context).primary,
            ),
          ),
          const SizedBox(height: AppSpacing.micro),
          Text(
            l10n.analyticsChartSubtitle,
            style: AppTypography.textTheme.bodySmall?.copyWith(
              color: AppColorPalette.of(context).onSurfaceVariant,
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
                  color: AppColorPalette.of(context).onSurfaceVariant,
                ),
              ),
            )
          else
            RepaintBoundary(child: _DailyBars(l10n: l10n, points: dailyPoints)),
          const SizedBox(height: AppSpacing.small),
          Divider(height: 1, color: AppColorPalette.of(context).outlineVariant),
          const SizedBox(height: AppSpacing.small),
          _ChartLegend(l10n: l10n),
        ],
      ),
    );
  }

  DailyConsumptionPoint? get _peakPoint =>
      dailyPoints.firstOrNullWhere((point) => point.isHighlightedPeak);
}

class _PeriodSegments extends StatelessWidget {
  const _PeriodSegments({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).surfaceContainer,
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
        color: selected ? AppColorPalette.of(context).surfaceContainerLowest : Colors.transparent,
        borderRadius: const BorderRadius.all(AppShapeTokens.standard),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: AppColorPalette.of(context).onSurface.withValues(alpha: 0.05),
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
            color: selected
                ? AppColorPalette.of(context).primary
                : AppColorPalette.of(context).onSurfaceVariant,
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
      color: AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.6),
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
      border: Border.all(color: AppColorPalette.of(context).secondary.withValues(alpha: 0.2)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.priority_high, color: AppColorPalette.of(context).error, size: 18),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: l10n.analyticsPeakPrefix),
                TextSpan(
                  text: point.consumptionKwh.toStringAsFixed(1),
                  style: TextStyle(
                    color: AppColorPalette.of(context).error,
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
              color: AppColorPalette.of(context).primary,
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
        Divider(height: 1, color: AppColorPalette.of(context).outlineVariant),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = switch (point.band) {
      AnalyticsConsumptionBand.peak =>
        isDark ? AppColorPalette.of(context).primary : AppColorPalette.of(context).primaryContainer,
      AnalyticsConsumptionBand.moderate => AppColorPalette.of(context).secondaryContainer,
      AnalyticsConsumptionBand.economical => AppColorPalette.of(context).surfaceContainer,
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
              color: point.isHighlightedPeak
                  ? (isDark
                        ? AppColorPalette.of(context).onPrimary
                        : AppColorPalette.of(context).primary)
                  : AppColorPalette.of(context).onSurfaceVariant,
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
                          color: AppColorPalette.of(context).secondary.withValues(alpha: 0.3),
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
                  color: point.isHighlightedPeak
                      ? AppColorPalette.of(context).primary
                      : AppColorPalette.of(context).onSurfaceVariant,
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
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      runAlignment: WrapAlignment.center,
      spacing: AppSpacing.small,
      runSpacing: AppSpacing.small,
      children: [
        _LegendItem(
          color: isDark ? palette.primary : palette.primaryContainer,
          label: l10n.analyticsLegendPeak,
        ),
        _LegendItem(
          color: palette.secondaryContainer,
          label: l10n.analyticsLegendModerate,
        ),
        _LegendItem(
          color: palette.surfaceContainer,
          label: l10n.analyticsLegendEconomical,
        ),
      ],
    );
  }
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
          color: AppColorPalette.of(context).onSurfaceVariant,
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
