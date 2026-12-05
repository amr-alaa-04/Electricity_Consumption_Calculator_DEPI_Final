/// Illustrative end-of-cycle estimate displayed by the budget screen.
final class BudgetEndOfCycleProjection {
  const BudgetEndOfCycleProjection({
    required this.estimatedCostEgp,
    required this.isWithinBudget,
    required this.estimatedSurplusEgp,
  }) : assert(estimatedCostEgp >= 0),
       assert(estimatedSurplusEgp >= 0);

  final double estimatedCostEgp;
  final bool isWithinBudget;
  final double estimatedSurplusEgp;
}
