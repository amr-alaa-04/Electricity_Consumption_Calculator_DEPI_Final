import 'budget_end_of_cycle_projection.dart';
import 'budget_household_savings_tip.dart';
import 'budget_settings.dart';
import 'budget_status_scenario.dart';

/// Data snapshot required for Monthly Budget Management.
final class MonthlyBudget {
  MonthlyBudget({
    required this.initialBudgetCapEgp,
    required this.initialStatus,
    required List<BudgetStatusScenario> scenarios,
    required this.settings,
    required this.endOfCycleProjection,
    required this.householdSavingsTip,
  }) : scenarios = List.unmodifiable(scenarios),
       assert(initialBudgetCapEgp >= 0),
       assert(scenarios.isNotEmpty);

  final double initialBudgetCapEgp;
  final BudgetStatus initialStatus;
  final List<BudgetStatusScenario> scenarios;
  final BudgetSettings settings;
  final BudgetEndOfCycleProjection endOfCycleProjection;
  final BudgetHouseholdSavingsTip householdSavingsTip;
}
