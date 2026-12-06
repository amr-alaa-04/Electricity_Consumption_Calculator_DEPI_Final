import 'appliance.dart';

/// Represents the optimization outcome for an individual controllable appliance.
class AllocatedAppliance {
  final ControllableAppliance appliance;
  final int allocatedUnits; // Hours (hourly) or Cycles (cycleBased)
  final double allocatedKwh;

  const AllocatedAppliance({
    required this.appliance,
    required this.allocatedUnits,
    required this.allocatedKwh,
  });

  double get percentageOfRequested =>
      appliance.maxUnits > 0 ? (allocatedUnits / appliance.maxUnits) * 100.0 : 100.0;

  bool get isFullySatisfied => allocatedUnits >= appliance.maxUnits;
  bool get isMinFulfilled => allocatedUnits >= appliance.minUnits;

  Map<String, dynamic> toJson() => {
        'appliance': appliance.toJson(),
        'allocated_units': allocatedUnits,
        'allocated_kwh': allocatedKwh,
        'percentage': percentageOfRequested,
      };
}

/// Comprehensive outcome of the 4-layer exact energy optimization run.
class OptimizationResult {
  final double budgetEgp;
  final double maxBudgetKwh;
  final double currentMeterKwh;
  final double remainingKwh;
  final double baselineReservedKwh;
  final double availableKwhForAppliances;
  final double totalAllocatedAppliancesKwh;
  final double totalProjectedKwh;
  final double projectedBillEgp;
  final double leftoverKwh;
  final bool isDeficit;
  final double deficitKwh;
  final bool isAutoSmartMode;
  final List<AllocatedAppliance> allocations;

  const OptimizationResult({
    required this.budgetEgp,
    required this.maxBudgetKwh,
    required this.currentMeterKwh,
    required this.remainingKwh,
    required this.baselineReservedKwh,
    required this.availableKwhForAppliances,
    required this.totalAllocatedAppliancesKwh,
    required this.totalProjectedKwh,
    required this.projectedBillEgp,
    required this.leftoverKwh,
    required this.isDeficit,
    required this.deficitKwh,
    required this.isAutoSmartMode,
    required this.allocations,
  });

  /// Factory for deficit state when remaining kWh cannot even cover household baseline.
  factory OptimizationResult.baselineDeficit({
    required double budgetEgp,
    required double maxBudgetKwh,
    required double currentMeterKwh,
    required double remainingKwh,
    required double baselineReservedKwh,
    required bool isAutoSmartMode,
    required List<ControllableAppliance> appliances,
  }) {
    final deficitKwh = (baselineReservedKwh - remainingKwh).clamp(0.0, double.infinity);
    return OptimizationResult(
      budgetEgp: budgetEgp,
      maxBudgetKwh: maxBudgetKwh,
      currentMeterKwh: currentMeterKwh,
      remainingKwh: remainingKwh,
      baselineReservedKwh: baselineReservedKwh,
      availableKwhForAppliances: 0.0,
      totalAllocatedAppliancesKwh: 0.0,
      totalProjectedKwh: currentMeterKwh + remainingKwh,
      projectedBillEgp: budgetEgp,
      leftoverKwh: 0.0,
      isDeficit: true,
      deficitKwh: deficitKwh,
      isAutoSmartMode: isAutoSmartMode,
      allocations: appliances
          .map((a) => AllocatedAppliance(appliance: a, allocatedUnits: 0, allocatedKwh: 0.0))
          .toList(),
    );
  }
}
