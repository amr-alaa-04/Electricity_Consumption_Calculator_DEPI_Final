import '../../domain/entities/budget_end_of_cycle_projection.dart';
import '../../domain/entities/budget_household_savings_tip.dart';
import '../../domain/entities/budget_settings.dart';
import '../../domain/entities/budget_spending_metrics.dart';
import '../../domain/entities/budget_status_scenario.dart';
import '../../domain/entities/monthly_budget.dart';

/// Provides illustrative values from the Screen 26 design reference.
class BudgetDemoDataSource {
  const BudgetDemoDataSource();

  static final MonthlyBudget _monthlyBudget = MonthlyBudget(
    initialBudgetCapEgp: 600,
    initialStatus: BudgetStatus.warning,
    scenarios: const [
      BudgetStatusScenario(
        status: BudgetStatus.normal,
        metrics: BudgetSpendingMetrics(
          budgetCapEgp: 600,
          warningThresholdEgp: 480,
          spentEgp: 330,
          percentageConsumed: 55,
          remainingBudgetEgp: 270,
        ),
      ),
      BudgetStatusScenario(
        status: BudgetStatus.warning,
        metrics: BudgetSpendingMetrics(
          budgetCapEgp: 600,
          warningThresholdEgp: 480,
          spentEgp: 485.50,
          percentageConsumed: 81,
          remainingBudgetEgp: 114.50,
        ),
        daysUntilCapAtCurrentPace: 5,
      ),
      BudgetStatusScenario(
        status: BudgetStatus.critical,
        metrics: BudgetSpendingMetrics(
          budgetCapEgp: 600,
          warningThresholdEgp: 480,
          spentEgp: 645,
          percentageConsumed: 108,
          amountOverBudgetEgp: 45,
        ),
      ),
    ],
    settings: BudgetSettings(
      minimumCapEgp: 100,
      maximumCapEgp: 5000,
      capStepEgp: 10,
      capPresetsEgp: [400, 600, 800, 1200],
      billingCycleStartDay: 1,
      billingCycleStartDayOptions: [1, 15],
      enabledAlerts: {
        BudgetAlertThreshold.preventive80: true,
        BudgetAlertThreshold.breach100: true,
      },
    ),
    endOfCycleProjection: const BudgetEndOfCycleProjection(
      estimatedCostEgp: 520,
      isWithinBudget: true,
      estimatedSurplusEgp: 80,
    ),
    householdSavingsTip: BudgetHouseholdSavingsTip(
      appliances: [BudgetTipAppliance.waterHeater, BudgetTipAppliance.airConditioner],
      dailyReductionHours: 1,
      estimatedMonthlySavingsEgp: 65,
    ),
  );

  Future<MonthlyBudget> getMonthlyBudget() async => _monthlyBudget;
}
