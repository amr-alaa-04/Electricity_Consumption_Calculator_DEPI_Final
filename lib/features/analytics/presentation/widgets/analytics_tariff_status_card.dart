import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/analytics_summary.dart';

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
      final details = Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.secondaryContainer.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.secondaryFixedDim.withValues(alpha: 0.3),
              ),
            ),
            child: const Icon(
              Icons.electric_meter_outlined,
              color: AppColors.secondaryFixed,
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
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.secondaryContainer,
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
                            color: AppColors.primary,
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
                    color: AppColors.onPrimary.withValues(alpha: 0.9),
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
              color: AppColors.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.micro),
          Text.rich(
            TextSpan(
              text: summary.estimatedBalanceEgp.toStringAsFixed(2),
              children: [
                TextSpan(
                  text: ' ${l10n.analyticsCurrencyUnit}',
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.end,
            style: AppTypography.textTheme.titleLarge?.copyWith(
              color: AppColors.onPrimary,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      );

      return ClipRRect(
        borderRadius: const BorderRadius.all(AppShapeTokens.medium),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.primary,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.12),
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
