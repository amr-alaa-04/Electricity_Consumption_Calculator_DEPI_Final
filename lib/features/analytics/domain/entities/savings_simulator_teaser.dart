/// Illustrative savings suggestion; this entity does not perform a simulation.
final class SavingsSimulatorTeaser {
  const SavingsSimulatorTeaser({
    required this.suggestedAirConditionerReductionHoursPerDay,
    required this.potentialMonthlySavingsEgp,
  }) : assert(suggestedAirConditionerReductionHoursPerDay >= 0),
       assert(potentialMonthlySavingsEgp >= 0);

  final double suggestedAirConditionerReductionHoursPerDay;
  final double potentialMonthlySavingsEgp;
}
