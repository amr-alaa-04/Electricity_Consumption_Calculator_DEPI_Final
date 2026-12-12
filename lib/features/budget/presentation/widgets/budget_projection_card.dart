import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/budget_end_of_cycle_projection.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class BudgetProjectionCard extends StatelessWidget {
  const BudgetProjectionCard({
    required this.l10n,
    required this.projection,
    super.key,
  });

  final AppLocalizations l10n;
  final BudgetEndOfCycleProjection projection;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    key: const ValueKey('budget-projection-card'),
    padding: const EdgeInsets.all(AppSpacing.medium),
    backgroundColor: AppColorPalette.of(context).surfaceContainer,
    borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    elevation: 0.5,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColorPalette.of(context).primaryContainer,
            borderRadius: BorderRadius.all(AppShapeTokens.medium),
          ),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              Icons.trending_up,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColorPalette.of(context).onPrimaryContainer
                  : AppColorPalette.of(context).onPrimary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.medium),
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
                  Text(
                    l10n.budgetProjectionTitle,
                    style: AppTypography.textTheme.labelSmall?.copyWith(
                      color: AppColorPalette.of(context).onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  _ForecastBadge(
                    label: projection.isWithinBudget
                        ? l10n.budgetProjectionSafeBadge
                        : l10n.budgetProjectionOverBudgetBadge,
                    isWithinBudget: projection.isWithinBudget,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.micro),
              Text.rich(
                TextSpan(
                  text: l10n.budgetProjectionEstimateLabel,
                  children: [
                    TextSpan(
                      text:
                          ' ${l10n.budgetAmountWithCurrency(projection.estimatedCostEgp.toStringAsFixed(2))}',
                      style: TextStyle(
                        color: AppColorPalette.of(context).primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: projection.isWithinBudget
                          ? ' ${l10n.budgetProjectionWithinBudget}'
                          : ' ${l10n.budgetProjectionOverBudgetBadge}',
                      style: TextStyle(
                        color: projection.isWithinBudget
                            ? AppColorPalette.of(context).secondary
                            : AppColorPalette.of(context).error,
                      ),
                    ),
                  ],
                ),
                style: AppTypography.textTheme.bodyMedium?.copyWith(
                  color: AppColorPalette.of(context).onSurface,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.small),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      projection.isWithinBudget
                          ? Icons.verified_outlined
                          : Icons.warning_amber_rounded,
                      size: 16,
                      color: projection.isWithinBudget
                          ? AppColorPalette.of(context).outline
                          : AppColorPalette.of(context).error,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.micro),
                  Expanded(
                    child: Text(
                      projection.isWithinBudget
                          ? l10n.budgetProjectionSurplus(
                              projection.estimatedSurplusEgp.toStringAsFixed(2),
                            )
                          : (Localizations.localeOf(context).languageCode == 'ar'
                                ? 'تجاوز متوقع بمقدار ${l10n.budgetAmountWithCurrency(projection.estimatedSurplusEgp.toStringAsFixed(2))}'
                                : 'Projected overrun: ${l10n.budgetAmountWithCurrency(projection.estimatedSurplusEgp.toStringAsFixed(2))}'),
                      style: AppTypography.textTheme.labelSmall?.copyWith(
                        color: projection.isWithinBudget
                            ? AppColorPalette.of(context).onSurfaceVariant
                            : AppColorPalette.of(context).error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ForecastBadge extends StatelessWidget {
  const _ForecastBadge({required this.label, required this.isWithinBudget});

  final String label;
  final bool isWithinBudget;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: isWithinBudget
          ? AppColorPalette.of(context).secondaryContainer
          : AppColorPalette.of(context).errorContainer,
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
          color: isWithinBudget
              ? AppColorPalette.of(context).onSecondaryContainer
              : AppColorPalette.of(context).onErrorContainer,
        ),
      ),
    ),
  );
}
