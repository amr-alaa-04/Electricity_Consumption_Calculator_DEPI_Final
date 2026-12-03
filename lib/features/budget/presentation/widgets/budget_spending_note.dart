import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/budget_status_scenario.dart';
import 'budget_status_style.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class BudgetSpendingNote extends StatelessWidget {
  const BudgetSpendingNote({
    required this.l10n,
    required this.scenario,
    super.key,
  });

  final AppLocalizations l10n;
  final BudgetStatusScenario scenario;

  @override
  Widget build(BuildContext context) {
    final style = BudgetStatusStyle.forStatus(context, scenario.status);
    final message = switch (scenario.status) {
      BudgetStatus.normal => l10n.budgetDailyNoteNormal,
      BudgetStatus.warning => _warningMessage(scenario),
      BudgetStatus.critical => _criticalMessage(scenario),
    };

    return DecoratedBox(
      key: const ValueKey('budget-daily-spending-note'),
      decoration: BoxDecoration(
        color: style.noteBackground,
        borderRadius: const BorderRadius.all(AppShapeTokens.standard),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro),
        child: Row(
          children: [
            Icon(style.noteIcon, color: style.accent, size: 20),
            const SizedBox(width: AppSpacing.small),
            Expanded(
              child: Text(
                message,
                style: AppTypography.textTheme.bodySmall?.copyWith(
                  color: AppColorPalette.of(context).onSurface,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _warningMessage(BudgetStatusScenario scenario) {
    final days = scenario.daysUntilCapAtCurrentPace;
    return days == null
        ? l10n.budgetDailyNoteWarningUnavailable
        : l10n.budgetDailyNoteWarning(days);
  }

  String _criticalMessage(BudgetStatusScenario scenario) {
    final amount = scenario.metrics.amountOverBudgetEgp;
    return amount == null
        ? l10n.budgetDailyNoteCriticalUnavailable
        : l10n.budgetDailyNoteCritical(amount.toStringAsFixed(2));
  }
}
