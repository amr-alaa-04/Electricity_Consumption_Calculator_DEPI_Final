import '../../domain/entities/monthly_budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_demo_data_source.dart';

/// Demo implementation of [BudgetRepository].
final class DemoBudgetRepository implements BudgetRepository {
  const DemoBudgetRepository({required this.dataSource});

  final BudgetDemoDataSource dataSource;

  @override
  Future<MonthlyBudget> getMonthlyBudget() => dataSource.getMonthlyBudget();
}
