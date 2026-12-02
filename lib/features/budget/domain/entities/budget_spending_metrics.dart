/// Illustrative figures for one budget status scenario.
final class BudgetSpendingMetrics {
  const BudgetSpendingMetrics({
    required this.budgetCapEgp,
    required this.warningThresholdEgp,
    required this.spentEgp,
    required this.percentageConsumed,
    this.remainingBudgetEgp,
    this.amountOverBudgetEgp,
  }) : assert(budgetCapEgp >= 0),
       assert(warningThresholdEgp >= 0),
       assert(spentEgp >= 0),
       assert(percentageConsumed >= 0),
       assert(remainingBudgetEgp == null || remainingBudgetEgp >= 0),
       assert(amountOverBudgetEgp == null || amountOverBudgetEgp >= 0),
       assert(remainingBudgetEgp == null || amountOverBudgetEgp == null);

  final double budgetCapEgp;
  final double warningThresholdEgp;
  final double spentEgp;
  final int percentageConsumed;

  /// Set for within-cap scenarios; omitted when the budget has been exceeded.
  final double? remainingBudgetEgp;

  /// Set for an over-budget scenario; omitted otherwise.
  final double? amountOverBudgetEgp;
}
