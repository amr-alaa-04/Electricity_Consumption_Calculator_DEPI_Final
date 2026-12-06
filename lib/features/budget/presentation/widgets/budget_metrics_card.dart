import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/budget_spending_metrics.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class BudgetMetricsCard extends StatelessWidget {
  const BudgetMetricsCard({
    required this.l10n,
    required this.metrics,
    required this.budgetCapEgp,
    required this.availableAmountEgp,
    required this.isOverBudget,
    super.key,
  });

  final AppLocalizations l10n;
  final BudgetSpendingMetrics metrics;
  final double budgetCapEgp;
  final double availableAmountEgp;
  final bool isOverBudget;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    key: const ValueKey('budget-metrics-card'),
    padding: const EdgeInsets.all(AppSpacing.small),
    backgroundColor: AppColorPalette.of(context).surfaceContainerLow,
    borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    elevation: 0,
    child: Row(
      children: [
        Expanded(
          child: _MetricTile(
            label: l10n.budgetMetricCap,
            amount: budgetCapEgp,
            currency: l10n.budgetCurrencyUnit,
            valueColor: AppColorPalette.of(context).onSurface,
          ),
        ),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: _MetricTile(
            label: l10n.budgetMetricCurrentEstimate,
            amount: metrics.spentEgp,
            currency: l10n.budgetMetricCurrencyPercent(
              l10n.budgetCurrencyUnit,
              metrics.percentageConsumed,
            ),
            valueColor: AppColorPalette.of(context).primary,
          ),
        ),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: () {
            final effectiveOverBudget =
                isOverBudget && metrics.spentEgp > budgetCapEgp;
            return _MetricTile(
              label: effectiveOverBudget
                  ? l10n.budgetMetricOverrun
                  : l10n.budgetMetricAvailable,
              amount: availableAmountEgp,
              currency: l10n.budgetCurrencyUnit,
              valueColor: effectiveOverBudget
                  ? AppColorPalette.of(context).error
                  : AppColorPalette.of(context).secondary,
            );
          }(),
        ),
      ],
    ),
  );
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.amount,
    required this.currency,
    required this.valueColor,
  });

  final String label;
  final double amount;
  final String currency;
  final Color valueColor;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).surfaceContainerLowest,
      borderRadius: BorderRadius.all(AppShapeTokens.standard),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.micro,
        vertical: AppSpacing.small,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: AppColorPalette.of(context).onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.micro),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amount.toStringAsFixed(2),
              style: AppTypography.textTheme.titleLarge?.copyWith(
                color: valueColor,
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Text(
            currency,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColorPalette.of(context).onSurfaceVariant
                  : AppColorPalette.of(context).outline,
            ),
          ),
        ],
      ),
    ),
  );
}
