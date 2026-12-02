import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/datasources/budget_demo_data_source.dart';
import 'data/repositories/demo_budget_repository.dart';
import 'domain/entities/monthly_budget.dart';
import 'domain/repositories/budget_repository.dart';

/// Composition boundary for the current Budget data source.
final budgetDemoDataSourceProvider = Provider<BudgetDemoDataSource>(
  (ref) => const BudgetDemoDataSource(),
);

/// Presentation-facing repository dependency.
final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => DemoBudgetRepository(
    dataSource: ref.watch(budgetDemoDataSourceProvider),
  ),
);

/// Loads the monthly budget through its domain repository contract.
final monthlyBudgetProvider = FutureProvider<MonthlyBudget>(
  (ref) => ref.watch(budgetRepositoryProvider).getMonthlyBudget(),
);
