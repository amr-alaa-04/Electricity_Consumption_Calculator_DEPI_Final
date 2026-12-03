import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/budget_household_savings_tip.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class BudgetHouseholdSavingsTipCard extends StatelessWidget {
  const BudgetHouseholdSavingsTipCard({
    required this.l10n,
    required this.tip,
    super.key,
  });

  final AppLocalizations l10n;
  final BudgetHouseholdSavingsTip tip;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    key: const ValueKey('budget-household-savings-tip'),
    padding: const EdgeInsets.all(AppSpacing.medium),
    borderRadius: const BorderRadius.all(AppShapeTokens.large),
    elevation: 1,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIconTile(
          icon: Icons.eco,
          size: 48,
          iconSize: 26,
          backgroundColor: AppColorPalette.of(context).secondaryContainer,
          iconColor: AppColorPalette.of(context).onSecondaryContainer,
          borderRadius: const BorderRadius.all(AppShapeTokens.large),
          semanticLabel: l10n.budgetHouseholdTipTitle,
        ),
        const SizedBox(width: AppSpacing.medium),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.budgetHouseholdTipTitle,
                style: AppTypography.textTheme.labelLarge?.copyWith(
                  color: AppColorPalette.of(context).onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.micro),
              Text(
                l10n.budgetHouseholdTipBody(
                  tip.appliances
                      .map((appliance) => _localizedApplianceName(appliance))
                      .join(l10n.budgetHouseholdTipAnd),
                  tip.dailyReductionHours,
                  l10n.budgetAmountWithCurrency(
                    tip.estimatedMonthlySavingsEgp.toStringAsFixed(2),
                  ),
                ),
                style: AppTypography.textTheme.bodySmall?.copyWith(
                  color: AppColorPalette.of(context).onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  String _localizedApplianceName(BudgetTipAppliance appliance) => switch (appliance) {
    BudgetTipAppliance.waterHeater => l10n.budgetHouseholdTipWaterHeater,
    BudgetTipAppliance.airConditioner => l10n.budgetHouseholdTipAirConditioner,
  };
}
