import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/appliance_breakdown.dart';
import '../../domain/entities/appliance_consumption.dart';
import 'analytics_appliance_style.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class AnalyticsApplianceDistribution extends StatelessWidget {
  const AnalyticsApplianceDistribution({
    required this.l10n,
    required this.breakdown,
    this.details,
    super.key,
  });

  final AppLocalizations l10n;
  final ApplianceBreakdown breakdown;
  final Widget? details;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    padding: const EdgeInsets.all(AppSpacing.medium),
    borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.analyticsApplianceDistributionTitle,
                    style: AppTypography.textTheme.headlineSmall?.copyWith(
                      color: AppColorPalette.of(context).primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.micro),
                  Text(
                    l10n.analyticsApplianceDistributionSubtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.textTheme.bodySmall?.copyWith(
                      color: AppColorPalette.of(context).onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColorPalette.of(context).secondaryContainer.withValues(alpha: 0.6),
                borderRadius: const BorderRadius.all(AppShapeTokens.pill),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.small,
                  vertical: AppSpacing.micro,
                ),
                child: Text(
                  l10n.analyticsActiveDevicesTemplate(
                    breakdown.appliances.length,
                  ),
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColorPalette.of(context).secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.medium),
        _DistributionSummary(l10n: l10n, breakdown: breakdown),
        if (details != null) ...[
          const SizedBox(height: AppSpacing.medium),
          details!,
        ],
      ],
    ),
  );
}

class _DistributionSummary extends StatelessWidget {
  const _DistributionSummary({required this.l10n, required this.breakdown});

  final AppLocalizations l10n;
  final ApplianceBreakdown breakdown;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final donut = _DonutSummary(l10n: l10n, breakdown: breakdown);
      final legend = _QuickApplianceLegend(
        l10n: l10n,
        appliances: breakdown.appliances,
      );
      final decoration = BoxDecoration(
        color: AppColorPalette.of(context).surfaceContainerLow,
        borderRadius: const BorderRadius.all(AppShapeTokens.medium),
        border: Border.all(
          color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.2),
        ),
      );

      if (constraints.maxWidth < 280) {
        return Container(
          decoration: decoration,
          padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro),
          child: Column(
            children: [
              donut,
              const SizedBox(height: AppSpacing.medium),
              legend,
            ],
          ),
        );
      }

      return Container(
        decoration: decoration,
        padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro),
        child: Row(
          children: [
            donut,
            const SizedBox(width: AppSpacing.medium),
            Expanded(child: legend),
          ],
        ),
      );
    },
  );
}

class _DonutSummary extends StatelessWidget {
  const _DonutSummary({required this.l10n, required this.breakdown});

  final AppLocalizations l10n;
  final ApplianceBreakdown breakdown;

  @override
  Widget build(BuildContext context) => Semantics(
    label: l10n.analyticsMonthlyConsumptionTotalTemplate(
      _formatWholeNumber(breakdown.totalMonthlyConsumptionKwh),
      l10n.analyticsMonthlyKwhUnit,
    ),
    child: ExcludeSemantics(
      child: SizedBox.square(
        dimension: 112,
        child: Stack(
          alignment: Alignment.center,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                key: const ValueKey('analytics-appliance-donut'),
                size: const Size.square(112),
                painter: _ApplianceDonutPainter(
                  breakdown.appliances,
                  AppColorPalette.of(context).surfaceContainerHigh,
                  [
                    for (final appliance in breakdown.appliances)
                      AnalyticsApplianceStyle.chartColor(context, appliance.type),
                  ],
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatWholeNumber(breakdown.totalMonthlyConsumptionKwh),
                  style: AppTypography.textTheme.headlineMedium?.copyWith(
                    color: AppColorPalette.of(context).primary,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  l10n.analyticsMonthlyKwhUnit,
                  textAlign: TextAlign.center,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColorPalette.of(context).onSurfaceVariant,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _QuickApplianceLegend extends StatelessWidget {
  const _QuickApplianceLegend({required this.l10n, required this.appliances});

  final AppLocalizations l10n;
  final List<ApplianceConsumption> appliances;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var index = 0; index < appliances.length; index++) ...[
        if (index > 0) const SizedBox(height: AppSpacing.small),
        _QuickLegendRow(l10n: l10n, appliance: appliances[index]),
      ],
    ],
  );
}

class _QuickLegendRow extends StatelessWidget {
  const _QuickLegendRow({required this.l10n, required this.appliance});

  final AppLocalizations l10n;
  final ApplianceConsumption appliance;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: AnalyticsApplianceStyle.chartColor(context, appliance.type),
          shape: BoxShape.circle,
        ),
      ),
      const SizedBox(width: AppSpacing.small - AppSpacing.micro),
      Expanded(
        child: Text(
          AnalyticsApplianceStyle.localizedName(l10n, appliance.type),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.textTheme.bodySmall?.copyWith(
            color: AppColorPalette.of(context).onSurface,
          ),
        ),
      ),
      const SizedBox(width: AppSpacing.micro),
      Text(
        l10n.analyticsPercentTemplate(
          _formatWholeNumber(appliance.sharePercent),
        ),
        style: AppTypography.textTheme.labelMedium?.copyWith(
          color: AppColorPalette.of(context).primary,
          fontWeight: FontWeight.w700,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    ],
  );
}

class _ApplianceDonutPainter extends CustomPainter {
  const _ApplianceDonutPainter(this.appliances, this.trackColor, this.colors);

  final List<ApplianceConsumption> appliances;
  final Color trackColor;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.shortestSide * 0.135;
    final radius = (size.shortestSide - strokeWidth) / 2;
    final center = size.center(Offset.zero);
    final bounds = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      bounds,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    var startAngle = -math.pi / 2;
    const gap = 0.025;
    for (var index = 0; index < appliances.length; index++) {
      final appliance = appliances[index];
      final sweepAngle = math.pi * 2 * appliance.sharePercent / 100;
      final visibleSweep = sweepAngle > gap ? sweepAngle - gap : 0.0;
      if (visibleSweep > 0) {
        canvas.drawArc(
          bounds,
          startAngle + gap / 2,
          visibleSweep,
          false,
          Paint()
            ..color = colors[index]
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = strokeWidth,
        );
      }
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _ApplianceDonutPainter oldDelegate) =>
      !identical(oldDelegate.appliances, appliances) ||
      oldDelegate.trackColor != trackColor ||
      !listEquals(oldDelegate.colors, colors);
}

String _formatWholeNumber(double value) => value.toStringAsFixed(0);
