import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/budget_status_scenario.dart';
import 'budget_status_style.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class BudgetStatusCard extends StatelessWidget {
  const BudgetStatusCard({
    required this.l10n,
    required this.scenario,
    required this.budgetCapEgp,
    super.key,
  });

  final AppLocalizations l10n;
  final BudgetStatusScenario scenario;
  final double budgetCapEgp;

  @override
  Widget build(BuildContext context) {
    final style = BudgetStatusStyle.forStatus(context, scenario.status);
    final metrics = scenario.metrics;

    return ClipRRect(
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
      child: Stack(
        children: [
          AppSurfaceCard(
            padding: const EdgeInsets.all(AppSpacing.medium),
            borderRadius: const BorderRadius.all(AppShapeTokens.medium),
            elevation: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.micro),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: style.iconBackground,
                          borderRadius: const BorderRadius.all(
                            AppShapeTokens.medium,
                          ),
                        ),
                        child: Icon(style.icon, color: style.foreground),
                      ),
                      const SizedBox(width: AppSpacing.small),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: AppSpacing.small,
                              runSpacing: AppSpacing.micro,
                              children: [
                                _StatusBadge(
                                  label: _statusLabel(scenario.status),
                                  style: style,
                                ),
                                Text(
                                  l10n.budgetConsumedPercent(
                                    metrics.percentageConsumed,
                                  ),
                                  style: AppTypography.textTheme.labelSmall?.copyWith(
                                    color: AppColorPalette.of(context).onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.micro),
                            Text(
                              _statusMessage(scenario),
                              style: AppTypography.textTheme.titleLarge?.copyWith(
                                color: AppColorPalette.of(context).onSurface,
                                fontWeight: FontWeight.w600,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.medium),
                ClipRRect(
                  borderRadius: const BorderRadius.all(AppShapeTokens.pill),
                  child: LinearProgressIndicator(
                    key: const ValueKey('budget-status-progress'),
                    value: metrics.percentageConsumed.clamp(0, 100) / 100,
                    minHeight: 12,
                    backgroundColor: AppColorPalette.of(context).surfaceContainerHigh,
                    valueColor: AlwaysStoppedAnimation(style.accent),
                  ),
                ),
                const SizedBox(height: AppSpacing.small),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.budgetZeroAmount,
                      style: AppTypography.textTheme.labelSmall?.copyWith(
                        color: AppColorPalette.of(context).onSurfaceVariant,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        l10n.budgetWarningThreshold(
                          _formatAmount(metrics.warningThresholdEgp),
                        ),
                        textAlign: TextAlign.center,
                        style: AppTypography.textTheme.labelSmall?.copyWith(
                          color: AppColorPalette.of(context).onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      l10n.budgetAmountWithCurrency(
                        _formatAmount(budgetCapEgp),
                      ),
                      style: AppTypography.textTheme.labelSmall?.copyWith(
                        color: AppColorPalette.of(context).onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PositionedDirectional(
            start: 0,
            end: 0,
            top: 0,
            child: ColoredBox(color: style.accent, child: const SizedBox(height: 6)),
          ),
        ],
      ),
    );
  }

  String _statusLabel(BudgetStatus status) => switch (status) {
    BudgetStatus.normal => l10n.budgetStatusNormal,
    BudgetStatus.warning => l10n.budgetStatusWarning,
    BudgetStatus.critical => l10n.budgetStatusCritical,
  };

  String _statusMessage(BudgetStatusScenario scenario) => switch (scenario.status) {
    BudgetStatus.normal => l10n.budgetStatusMessageNormal,
    BudgetStatus.warning => l10n.budgetStatusMessageWarning,
    BudgetStatus.critical => l10n.budgetStatusMessageCritical,
  };

  String _formatAmount(double value) => value.toStringAsFixed(2);
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.style});

  final String label;
  final BudgetStatusStyle style;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: style.badgeBackground,
      borderRadius: const BorderRadius.all(AppShapeTokens.pill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.micro,
      ),
      child: Text(
        label,
        style: AppTypography.textTheme.labelSmall?.copyWith(
          color: style.foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
