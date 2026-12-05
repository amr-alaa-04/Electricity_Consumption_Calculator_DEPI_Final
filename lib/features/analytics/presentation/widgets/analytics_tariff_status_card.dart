import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/analytics_summary.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class AnalyticsTariffStatusCard extends StatelessWidget {
  const AnalyticsTariffStatusCard({
    required this.l10n,
    required this.summary,
    super.key,
  });

  final AppLocalizations l10n;
  final AnalyticsSummary summary;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 360;
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final palette = AppColorPalette.of(context);
      final labelColor = isDark ? palette.onSurfaceVariant : palette.onPrimary;
      final details = Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColorPalette.of(context).secondaryContainer.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColorPalette.of(context).secondaryFixedDim.withValues(alpha: 0.3),
              ),
            ),
            child: Icon(
              Icons.electric_meter_outlined,
              color: AppColorPalette.of(context).secondaryFixed,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.small + AppSpacing.micro),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.small,
                  runSpacing: AppSpacing.micro,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.analyticsCurrentTier,
                      style: AppTypography.textTheme.labelSmall?.copyWith(
                        color: isDark ? labelColor : palette.onPrimaryContainer,
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColorPalette.of(context).secondaryContainer,
                        borderRadius: BorderRadius.all(AppShapeTokens.pill),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.small,
                          vertical: AppSpacing.micro / 2,
                        ),
                        child: Text(
                          l10n.analyticsTierTemplate(
                            summary.tariffTierNumber,
                          ),
                          style: AppTypography.textTheme.labelSmall?.copyWith(
                            color: AppColorPalette.of(context).primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.micro),
                Text(
                  _statusText(l10n, summary.consumptionStatus),
                  maxLines: compact ? 3 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.bodySmall?.copyWith(
                    color: isDark ? labelColor : palette.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      );

      final balance = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            l10n.analyticsEstimatedBalance,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: isDark ? labelColor : palette.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.micro),
          Text.rich(
            TextSpan(
              text: summary.estimatedBalanceEgp.toStringAsFixed(2),
              style: AppTypography.textTheme.titleLarge?.copyWith(
                color: isDark ? palette.primary : palette.onPrimary,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
              children: [
                TextSpan(
                  text: ' ${l10n.analyticsCurrencyUnit}',
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: isDark ? palette.onSurfaceVariant : palette.onPrimary,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.end,
            style: AppTypography.textTheme.titleLarge?.copyWith(
              color: isDark ? palette.primary : palette.onPrimary,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      );

      return ClipRRect(
        borderRadius: const BorderRadius.all(AppShapeTokens.medium),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isDark ? palette.primaryContainer : palette.primary,
            border: isDark ? Border.all(color: palette.primary.withValues(alpha: 0.2)) : null,
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? palette.onSurface.withValues(alpha: 0.08)
                    : palette.primary.withValues(alpha: 0.12),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro),
            child: compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      details,
                      const SizedBox(height: AppSpacing.small),
                      Align(alignment: AlignmentDirectional.centerEnd, child: balance),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: details),
                      const SizedBox(width: AppSpacing.small),
                      balance,
                    ],
                  ),
          ),
        ),
      );
    },
  );

  String _statusText(
    AppLocalizations l10n,
    AnalyticsConsumptionStatus status,
  ) => switch (status) {
    AnalyticsConsumptionStatus.stable => l10n.analyticsStableConsumption,
  };
}
