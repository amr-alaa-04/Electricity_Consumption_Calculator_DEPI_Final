import 'budget_end_of_cycle_projection.dart';
import 'budget_household_savings_tip.dart';
import 'budget_settings.dart';
import 'budget_status_scenario.dart';

/// Monthly budget snapshot combining status scenarios, settings, projection, and tip.
final class MonthlyBudget {
  MonthlyBudget({
    required this.initialBudgetCapEgp,
    required this.initialStatus,
    required List<BudgetStatusScenario> scenarios,
    required this.settings,
    required this.endOfCycleProjection,
    required this.householdSavingsTip,
  })  : scenarios = List.unmodifiable(scenarios),
        assert(initialBudgetCapEgp >= 0);

  final double initialBudgetCapEgp;
  final BudgetStatus initialStatus;
  final List<BudgetStatusScenario> scenarios;
  final BudgetSettings settings;
  final BudgetEndOfCycleProjection endOfCycleProjection;
  final BudgetHouseholdSavingsTip householdSavingsTip;
}

Map<String, dynamic> monthlyBudgetToSupabaseRow({
  required MonthlyBudget budget,
  required String userId,
  required String monthKey,
  Map<String, dynamic>? extraAllocations,
}) {
  return {
    'user_id': userId,
    'month_key': monthKey,
    'total_budget': budget.initialBudgetCapEgp,
    'allocations': {
      'initial_status': budget.initialStatus.name,
      'scenarios_count': budget.scenarios.length,
      ...?extraAllocations,
    },
    'updated_at': DateTime.now().toUtc().toIso8601String(),
  };
}