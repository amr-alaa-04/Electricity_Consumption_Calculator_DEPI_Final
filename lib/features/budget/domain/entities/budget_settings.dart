enum BudgetAlertThreshold { preventive80, breach100 }

/// Illustrative editable settings and supported options shown in the reference.
final class BudgetSettings {
  BudgetSettings({
    required this.minimumCapEgp,
    required this.maximumCapEgp,
    required this.capStepEgp,
    required List<double> capPresetsEgp,
    required this.billingCycleStartDay,
    required List<int> billingCycleStartDayOptions,
    required Map<BudgetAlertThreshold, bool> enabledAlerts,
  }) : capPresetsEgp = List.unmodifiable(capPresetsEgp),
       billingCycleStartDayOptions = List.unmodifiable(billingCycleStartDayOptions),
       enabledAlerts = Map.unmodifiable(enabledAlerts),
       assert(minimumCapEgp >= 0),
       assert(maximumCapEgp >= minimumCapEgp),
       assert(capStepEgp > 0),
       assert(billingCycleStartDay > 0);

  final double minimumCapEgp;
  final double maximumCapEgp;
  final double capStepEgp;
  final List<double> capPresetsEgp;
  final int billingCycleStartDay;
  final List<int> billingCycleStartDayOptions;
  final Map<BudgetAlertThreshold, bool> enabledAlerts;
}
