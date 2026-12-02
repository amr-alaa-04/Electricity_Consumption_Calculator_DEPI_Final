enum BudgetTipAppliance { airConditioner, waterHeater }

/// An illustrative energy-saving suggestion; it does not calculate savings.
final class BudgetHouseholdSavingsTip {
  BudgetHouseholdSavingsTip({
    required List<BudgetTipAppliance> appliances,
    required this.dailyReductionHours,
    required this.estimatedMonthlySavingsEgp,
  }) : appliances = List.unmodifiable(appliances),
       assert(dailyReductionHours > 0),
       assert(estimatedMonthlySavingsEgp >= 0);

  final List<BudgetTipAppliance> appliances;
  final int dailyReductionHours;
  final double estimatedMonthlySavingsEgp;
}
