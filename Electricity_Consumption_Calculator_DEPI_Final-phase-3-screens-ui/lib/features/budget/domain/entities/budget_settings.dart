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
  })  : capPresetsEgp = List.unmodifiable(capPresetsEgp),
        billingCycleStartDayOptions =
        List.unmodifiable(billingCycleStartDayOptions),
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

extension BudgetSettingsJson on BudgetSettings {
  Map<String, dynamic> toJson() {
    return {
      'minimumCapEgp': minimumCapEgp,
      'maximumCapEgp': maximumCapEgp,
      'capStepEgp': capStepEgp,
      'capPresetsEgp': capPresetsEgp,
      'billingCycleStartDay': billingCycleStartDay,
      'billingCycleStartDayOptions': billingCycleStartDayOptions,
      'enabledAlerts': {
        for (final entry in enabledAlerts.entries) entry.key.name: entry.value,
      },
    };
  }
}

BudgetSettings budgetSettingsFromJson(Map<String, dynamic> json) {
  final rawPresets = json['capPresetsEgp'] as List<dynamic>? ?? const [];
  final rawDays =
      json['billingCycleStartDayOptions'] as List<dynamic>? ?? const [];
  final rawAlerts = json['enabledAlerts'] as Map<dynamic, dynamic>? ?? const {};

  final parsedAlerts = <BudgetAlertThreshold, bool>{
    for (final threshold in BudgetAlertThreshold.values)
      threshold: rawAlerts[threshold.name] as bool? ?? true,
  };

  return BudgetSettings(
    minimumCapEgp: (json['minimumCapEgp'] as num?)?.toDouble() ?? 0,
    maximumCapEgp: (json['maximumCapEgp'] as num?)?.toDouble() ?? 10000,
    capStepEgp: (json['capStepEgp'] as num?)?.toDouble() ?? 50,
    capPresetsEgp: rawPresets.whereType<num>().map((e) => e.toDouble()).toList(),
    billingCycleStartDay: (json['billingCycleStartDay'] as num?)?.toInt() ?? 1,
    billingCycleStartDayOptions:
    rawDays.whereType<num>().map((e) => e.toInt()).toList(),
    enabledAlerts: parsedAlerts,
  );
}