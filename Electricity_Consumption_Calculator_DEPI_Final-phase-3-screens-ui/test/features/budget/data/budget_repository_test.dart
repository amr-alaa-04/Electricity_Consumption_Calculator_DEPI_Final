import 'package:electricity_consumption_calculator/features/budget/data/datasources/budget_demo_data_source.dart';
import 'package:electricity_consumption_calculator/features/budget/data/repositories/demo_budget_repository.dart';
import 'package:electricity_consumption_calculator/features/budget/domain/entities/budget_household_savings_tip.dart';
import 'package:electricity_consumption_calculator/features/budget/domain/entities/monthly_budget.dart';
import 'package:electricity_consumption_calculator/features/budget/domain/entities/budget_status_scenario.dart';
import 'package:electricity_consumption_calculator/features/budget/domain/repositories/budget_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DemoBudgetRepository', () {
    final repository = DemoBudgetRepository(
      dataSource: const BudgetDemoDataSource(),
    );

    test('returns initial warning budget and cap', () async {
      final budget = await repository.getMonthlyBudget();
      final warning = budget.scenarios.singleWhere(
        (scenario) => scenario.status == BudgetStatus.warning,
      );

      expect(budget.initialBudgetCapEgp, 600);
      expect(budget.initialStatus, BudgetStatus.warning);
      expect(warning.metrics.spentEgp, 485.50);
      expect(warning.metrics.percentageConsumed, 81);
      expect(warning.metrics.remainingBudgetEgp, 114.50);
    });

    test('preserves normal, warning, and critical scenario values', () async {
      final budget = await repository.getMonthlyBudget();
      final scenarios = {
        for (final scenario in budget.scenarios) scenario.status: scenario.metrics,
      };

      expect(budget.scenarios, hasLength(3));
      expect(scenarios[BudgetStatus.normal]?.percentageConsumed, 55);
      expect(scenarios[BudgetStatus.normal]?.spentEgp, 330);
      expect(scenarios[BudgetStatus.normal]?.remainingBudgetEgp, 270);
      expect(scenarios[BudgetStatus.warning]?.percentageConsumed, 81);
      expect(scenarios[BudgetStatus.warning]?.spentEgp, 485.50);
      expect(scenarios[BudgetStatus.warning]?.remainingBudgetEgp, 114.50);
      expect(scenarios[BudgetStatus.critical]?.percentageConsumed, 108);
      expect(scenarios[BudgetStatus.critical]?.spentEgp, 645);
      expect(scenarios[BudgetStatus.critical]?.amountOverBudgetEgp, 45);
      expect(scenarios[BudgetStatus.critical]?.remainingBudgetEgp, isNull);
      expect(scenarios[BudgetStatus.normal]?.warningThresholdEgp, 480);
    });

    test('provides reference settings, projection, and savings tip', () async {
      final budget = await repository.getMonthlyBudget();

      expect(budget.settings.minimumCapEgp, 100);
      expect(budget.settings.maximumCapEgp, 5000);
      expect(budget.settings.capStepEgp, 10);
      expect(budget.settings.capPresetsEgp, [400, 600, 800, 1200]);
      expect(budget.settings.billingCycleStartDay, 1);
      expect(budget.settings.billingCycleStartDayOptions, [1, 15]);
      expect(budget.settings.enabledAlerts.values, everyElement(isTrue));
      expect(budget.endOfCycleProjection.estimatedCostEgp, 520);
      expect(budget.endOfCycleProjection.isWithinBudget, isTrue);
      expect(budget.endOfCycleProjection.estimatedSurplusEgp, 80);
      expect(
        budget.householdSavingsTip.appliances,
        [BudgetTipAppliance.waterHeater, BudgetTipAppliance.airConditioner],
      );
      expect(budget.householdSavingsTip.dailyReductionHours, 1);
      expect(budget.householdSavingsTip.estimatedMonthlySavingsEgp, 65);
    });

    test('repository delegates to its configured data source', () async {
      final expected = await const BudgetDemoDataSource().getMonthlyBudget();
      final repository = DemoBudgetRepository(
        dataSource: _StubBudgetDataSource(expected),
      );

      expect(await repository.getMonthlyBudget(), same(expected));
      expect(repository, isA<BudgetRepository>());
    });
  });
}

class _StubBudgetDataSource extends BudgetDemoDataSource {
  _StubBudgetDataSource(this.budget);

  final MonthlyBudget budget;

  @override
  Future<MonthlyBudget> getMonthlyBudget() async => budget;
}
