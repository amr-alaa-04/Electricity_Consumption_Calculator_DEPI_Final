import '../entities/monthly_budget.dart';

/// Supplies the budget snapshot without exposing the underlying data source.
abstract class BudgetRepository {
  Future<MonthlyBudget> getMonthlyBudget();
}