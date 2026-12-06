import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/budget_status_scenario.dart';
import '../controllers/budget_management_controller.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

/// Segmented selector for OR budget utilization modes (Eco 80%, Balanced 95%, Full 100%).
class BudgetOptimizationModeSelector extends StatelessWidget {
  const BudgetOptimizationModeSelector({
    required this.selectedMode,
    required this.onSelected,
    super.key,
  });

  final BudgetOptimizationMode selectedMode;
  final ValueChanged<BudgetOptimizationMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return DecoratedBox(
      key: const ValueKey('budget-optimization-mode-selector'),
      decoration: BoxDecoration(
        color: AppColorPalette.of(context).surfaceContainerHigh,
        borderRadius: const BorderRadius.all(AppShapeTokens.medium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.micro),
        child: Row(
          children: [
            for (final mode in BudgetOptimizationMode.values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _ScenarioOption(
                    label: _labelFor(mode, isArabic),
                    selected: mode == selectedMode,
                    onTap: () => onSelected(mode),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _labelFor(BudgetOptimizationMode mode, bool isArabic) => switch (mode) {
    BudgetOptimizationMode.eco => isArabic ? 'اقتصادي (80%)' : 'Eco (80%)',
    BudgetOptimizationMode.balanced => isArabic ? 'متوازن (95%)' : 'Balanced (95%)',
    BudgetOptimizationMode.full => isArabic ? 'كامل (100%)' : 'Full (100%)',
  };
}

class BudgetScenarioSelector extends StatelessWidget {
  const BudgetScenarioSelector({
    required this.l10n,
    required this.scenarios,
    required this.selectedStatus,
    required this.onSelected,
    super.key,
  });

  final AppLocalizations l10n;
  final List<BudgetStatusScenario> scenarios;
  final BudgetStatus selectedStatus;
  final ValueChanged<BudgetStatus> onSelected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).surfaceContainerHigh,
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.micro),
      child: Row(
        children: [
          for (final scenario in scenarios)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: _ScenarioOption(
                  label: _labelFor(scenario.status),
                  selected: scenario.status == selectedStatus,
                  onTap: () => onSelected(scenario.status),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  String _labelFor(BudgetStatus status) => switch (status) {
    BudgetStatus.normal => l10n.budgetScenarioNormal,
    BudgetStatus.warning => l10n.budgetScenarioWarning,
    BudgetStatus.critical => l10n.budgetScenarioCritical,
  };
}

class _ScenarioOption extends StatelessWidget {
  const _ScenarioOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? AppColorPalette.of(context).surfaceContainerLowest : Colors.transparent,
      borderRadius: const BorderRadius.all(AppShapeTokens.standard),
      child: InkWell(
        borderRadius: const BorderRadius.all(AppShapeTokens.standard),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.micro,
            vertical: AppSpacing.small,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: selected
                  ? AppColorPalette.of(context).primary
                  : AppColorPalette.of(context).onSurfaceVariant,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    ),
  );
}
