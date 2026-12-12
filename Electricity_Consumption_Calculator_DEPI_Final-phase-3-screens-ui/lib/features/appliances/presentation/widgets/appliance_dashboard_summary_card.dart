import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/appliance_management_summary.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ApplianceDashboardSummaryCard extends StatelessWidget {
  const ApplianceDashboardSummaryCard({
    required this.l10n,
    required this.summary,
    required this.largestConsumerName,
    required this.onAnalyzePressed,
    super.key,
  });

  final AppLocalizations l10n;
  final ApplianceManagementSummary summary;
  final String largestConsumerName;
  final VoidCallback onAnalyzePressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      key: const ValueKey('appliances-summary-card'),
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: palette.primaryContainer,
        borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
        boxShadow: [
          BoxShadow(
            color: palette.primary.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.small,
            runSpacing: AppSpacing.small,
            children: [
              _SummaryBadge(
                icon: Icons.devices,
                label: l10n.appliancesActiveCount(summary.activeApplianceCount),
                backgroundColor: (isDark ? palette.onPrimaryContainer : palette.onPrimary)
                    .withValues(alpha: 0.12),
                foregroundColor: palette.secondaryFixed,
              ),
              _SummaryBadge(
                icon: Icons.eco,
                label: l10n.appliancesEfficiencyPercent(summary.efficiencyPercent),
                backgroundColor: palette.secondaryContainer,
                foregroundColor: palette.primary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          Divider(
            color: (isDark ? palette.onPrimaryContainer : palette.onPrimary).withValues(
              alpha: 0.14,
            ),
            height: 1,
          ),
          const SizedBox(height: AppSpacing.medium),
          Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  label: l10n.appliancesMonthlyConsumptionLabel,
                  value: summary.totalMonthlyConsumptionKwh.toStringAsFixed(0),
                  unit: l10n.appliancesKwhPerMonth,
                  valueColor: isDark ? palette.onPrimaryContainer : palette.onPrimary,
                  unitColor: palette.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: _SummaryMetric(
                  label: l10n.appliancesEstimatedCostTier(summary.tariffTierNumber),
                  value: summary.estimatedMonthlyCostEgp.toStringAsFixed(2),
                  unit: l10n.appliancesEgpUnit,
                  valueColor: palette.secondaryFixed,
                  unitColor: palette.secondaryFixed,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          Divider(
            color: (isDark ? palette.onPrimaryContainer : palette.onPrimary).withValues(
              alpha: 0.14,
            ),
            height: 1,
          ),
          const SizedBox(height: AppSpacing.small),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.small,
            runSpacing: AppSpacing.small,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: Text(
                  l10n.appliancesLargestConsumer(
                    largestConsumerName,
                    summary.largestConsumerSharePercent,
                  ),
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: isDark
                        ? palette.onPrimaryContainer.withValues(alpha: 0.9)
                        : palette.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
              ),
              TextButton(
                onPressed: onAnalyzePressed,
                style: TextButton.styleFrom(
                  foregroundColor: AppColorPalette.of(context).secondaryFixed,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.micro),
                  minimumSize: const Size(0, 36),
                ),
                child: Text(l10n.appliancesAnalyzeTiers),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.unit,
    required this.valueColor,
    required this.unitColor,
  });

  final String label;
  final String value;
  final String unit;
  final Color valueColor;
  final Color unitColor;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.textTheme.labelSmall?.copyWith(
          color: AppColorPalette.of(context).onPrimaryContainer,
        ),
      ),
      const SizedBox(height: AppSpacing.micro),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: AppTypography.textTheme.headlineMedium?.copyWith(
                color: valueColor,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: AppSpacing.micro),
            Text(
              unit,
              style: AppTypography.textTheme.labelSmall?.copyWith(color: unitColor),
            ),
          ],
        ),
      ),
    ],
  );
}

class _SummaryBadge extends StatelessWidget {
  const _SummaryBadge({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: const BorderRadius.all(AppShapeTokens.pill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.micro,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: foregroundColor),
          const SizedBox(width: AppSpacing.micro),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
