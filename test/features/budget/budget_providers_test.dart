import 'package:electricity_consumption_calculator/features/budget/budget_providers.dart';
import 'package:electricity_consumption_calculator/features/budget/data/repositories/demo_budget_repository.dart';
import 'package:electricity_consumption_calculator/features/budget/domain/entities/budget_status_scenario.dart';
import 'package:electricity_consumption_calculator/features/budget/domain/repositories/budget_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('providers expose repository and all budget scenarios', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(budgetRepositoryProvider), isA<DemoBudgetRepository>());
    expect(container.read(budgetRepositoryProvider), isA<BudgetRepository>());

    final budget = await container.read(monthlyBudgetProvider.future);

    expect(budget.initialBudgetCapEgp, 600);
    expect(budget.scenarios.map((scenario) => scenario.status), [
      BudgetStatus.normal,
      BudgetStatus.warning,
      BudgetStatus.critical,
    ]);
  });
}
