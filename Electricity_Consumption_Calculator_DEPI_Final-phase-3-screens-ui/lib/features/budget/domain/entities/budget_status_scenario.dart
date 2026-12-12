import 'budget_spending_metrics.dart';

enum BudgetStatus { normal, warning, critical }

/// A reference scenario and its already supplied display metrics.
final class BudgetStatusScenario {
  const BudgetStatusScenario({
    required this.status,
    required this.metrics,
    this.daysUntilCapAtCurrentPace,
  }) : assert(daysUntilCapAtCurrentPace == null || daysUntilCapAtCurrentPace > 0);

  final BudgetStatus status;
  final BudgetSpendingMetrics metrics;
  final int? daysUntilCapAtCurrentPace;
}
