import 'dart:math';

import 'package:dartx/dartx.dart';
import 'package:flutter/foundation.dart';

import 'egyptian_tariff_solver.dart';

enum OptimizerApplianceCategory {
  essential,
  comfort,
  leisure,
}

extension OptimizerApplianceCategoryX on OptimizerApplianceCategory {
  double get weight => switch (this) {
    OptimizerApplianceCategory.essential => 10.0,
    OptimizerApplianceCategory.comfort => 6.0,
    OptimizerApplianceCategory.leisure => 3.0,
  };
}

enum OptimizerLoadBehavior {
  hourly,
  cycleBased,
}

class OptimizerAppliance {
  const OptimizerAppliance({
    required this.id,
    required this.name,
    required this.category,
    required this.behavior,
    required this.powerWatt,
    required this.kwhPerUnit,
    this.minUnits = 0,
    required this.maxUnits,
    this.userRank = 1,
    this.isEssential24x7 = false,
  });

  final String id;
  final String name;
  final OptimizerApplianceCategory category;
  final OptimizerLoadBehavior behavior;
  final double powerWatt;
  final double kwhPerUnit;
  final int minUnits;
  final int maxUnits;
  final int userRank;
  final bool isEssential24x7;
}

class HouseholdBaselineModel {
  const HouseholdBaselineModel({
    this.fridgesCount = 1,
    this.routersCount = 1,
    this.activeLampsCount = 5,
    this.lampWatt = 10.0,
    this.lampHoursPerDay = 5.0,
    this.phonesCount = 2,
    this.laptopsCount = 1,
    this.standbyVampireLoadKwhPerDay = 0.3,
    this.remainingDaysInMonth = 30,
  });

  final int fridgesCount;
  final int routersCount;
  final int activeLampsCount;
  final double lampWatt;
  final double lampHoursPerDay;
  final int phonesCount;
  final int laptopsCount;
  final double standbyVampireLoadKwhPerDay;
  final int remainingDaysInMonth;

  static const double kwhPerFridgeDay = 2.2;
  static const double kwhPerRouterDay = 0.25;
  static const double kwhPerPhoneDay = 0.018;
  static const double kwhPerLaptopDay = 0.18;

  double get dailyBaselineKwh =>
      (fridgesCount * kwhPerFridgeDay) +
      (routersCount * kwhPerRouterDay) +
      (activeLampsCount * (lampWatt / 1000.0) * lampHoursPerDay) +
      (phonesCount * kwhPerPhoneDay) +
      (laptopsCount * kwhPerLaptopDay) +
      standbyVampireLoadKwhPerDay;

  double get baselineReservedKwh => dailyBaselineKwh * remainingDaysInMonth;
}

class AllocatedApplianceResult {
  const AllocatedApplianceResult({
    required this.appliance,
    required this.allocatedUnits,
    required this.allocatedKwh,
  });

  final OptimizerAppliance appliance;
  final int allocatedUnits;
  final double allocatedKwh;

  double get percentageOfRequested =>
      appliance.maxUnits > 0 ? (allocatedUnits / appliance.maxUnits) * 100.0 : 100.0;

  /// Equivalent daily operating hours assuming a 30-day billing cycle.
  double get dailyHours => allocatedUnits / 30.0;

  bool get isFullySatisfied => allocatedUnits >= appliance.maxUnits;
  bool get isMinFulfilled => allocatedUnits >= appliance.minUnits;
  bool get isLocked24x7 => appliance.isEssential24x7;
}

class BudgetOptimizationResult {
  const BudgetOptimizationResult({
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
    this.fixedServiceFeeEgp = 0.0,
    this.variableBudgetEgp = 0.0,
    this.variableBillEgp = 0.0,
    this.essential24x7ExceedsBudget = false,
  });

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
  final List<AllocatedApplianceResult> allocations;
  final double fixedServiceFeeEgp;
  final double variableBudgetEgp;
  final double variableBillEgp;
  final bool essential24x7ExceedsBudget;

  factory BudgetOptimizationResult.baselineDeficit({
    required double budgetEgp,
    required double maxBudgetKwh,
    required double currentMeterKwh,
    required double remainingKwh,
    required double baselineReservedKwh,
    required bool isAutoSmartMode,
    required List<OptimizerAppliance> appliances,
  }) {
    final deficitKwh = (baselineReservedKwh - remainingKwh).clamp(0.0, double.infinity);
    return BudgetOptimizationResult(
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
          .map(
            (a) => AllocatedApplianceResult(
              appliance: a,
              allocatedUnits: 0,
              allocatedKwh: 0.0,
            ),
          )
          .toList(),
    );
  }
}

class _OptimizeRequest {
  const _OptimizeRequest({
    required this.tariffConfig,
    required this.budgetEgp,
    required this.currentMeterKwh,
    required this.baseline,
    required this.appliances,
    required this.isAutoSmartMode,
  });

  final EgyptianTariffSolver tariffConfig;
  final double budgetEgp;
  final double currentMeterKwh;
  final HouseholdBaselineModel baseline;
  final List<OptimizerAppliance> appliances;
  final bool isAutoSmartMode;
}

/// 100% Offline Exact Bounded Knapsack Dynamic Programming Optimizer
/// with 4-Layer Household Energy Model and Egyptian Progressive Tariff Inversion.
class ExactEnergyOptimizerService {
  const ExactEnergyOptimizerService({
    this.tariffConfig = EgyptianTariffSolver.defaultEgyptianResidential,
  });

  final EgyptianTariffSolver tariffConfig;

  /// Scale factor for DP matrix: 20 discrete units per 1.0 kWh (0.05 kWh precision).
  static const int scale = 20;

  /// Runs the OR solver asynchronously in a background isolate so the UI never stutters.
  Future<BudgetOptimizationResult> optimizeAsync({
    required double budgetEgp,
    required double currentMeterKwh,
    required HouseholdBaselineModel baseline,
    required List<OptimizerAppliance> appliances,
    required bool isAutoSmartMode,
  }) {
    return compute(
      _isolateOptimize,
      _OptimizeRequest(
        tariffConfig: tariffConfig,
        budgetEgp: budgetEgp,
        currentMeterKwh: currentMeterKwh,
        baseline: baseline,
        appliances: appliances,
        isAutoSmartMode: isAutoSmartMode,
      ),
    );
  }

  /// Synchronous entrypoint (useful for deterministic unit tests).
  BudgetOptimizationResult optimize({
    required double budgetEgp,
    required double currentMeterKwh,
    required HouseholdBaselineModel baseline,
    required List<OptimizerAppliance> appliances,
    required bool isAutoSmartMode,
  }) {
    final breakdown = tariffConfig.decomposeBudget(budgetEgp);
    final maxBudgetKwh = breakdown.maxAllowedKwh;
    final remainingKwh = max(0.0, maxBudgetKwh - currentMeterKwh);
    final baselineReservedKwh = baseline.baselineReservedKwh;

    if (remainingKwh < baselineReservedKwh) {
      return BudgetOptimizationResult.baselineDeficit(
        budgetEgp: budgetEgp,
        maxBudgetKwh: maxBudgetKwh,
        currentMeterKwh: currentMeterKwh,
        remainingKwh: remainingKwh,
        baselineReservedKwh: baselineReservedKwh,
        isAutoSmartMode: isAutoSmartMode,
        appliances: appliances,
      );
    }

    final availableKwhForAppliances = remainingKwh - baselineReservedKwh;

    final locked24x7 = appliances.where((a) => a.isEssential24x7).toList();
    if (locked24x7.isNotEmpty) {
      final lockedKwh = locked24x7.sumBy((a) => a.maxUnits * a.kwhPerUnit);
      final flexible = appliances.where((a) => !a.isEssential24x7).toList();
      final lockedById = <String, AllocatedApplianceResult>{
        for (final a in locked24x7)
          a.id: AllocatedApplianceResult(
            appliance: a,
            allocatedUnits: a.maxUnits,
            allocatedKwh: a.maxUnits * a.kwhPerUnit,
          ),
      };

      if (lockedKwh > availableKwhForAppliances) {
        final combined = appliances.map((a) {
          return lockedById[a.id] ??
              AllocatedApplianceResult(
                appliance: a,
                allocatedUnits: 0,
                allocatedKwh: 0.0,
              );
        }).toList(growable: false);
        final totalProjectedKwh =
            currentMeterKwh + baselineReservedKwh + lockedKwh;
        final fixedFee = tariffConfig.fixedServiceFeeForKwh(totalProjectedKwh);
        final varBill = tariffConfig.consumptionCostForKwh(totalProjectedKwh);
        return BudgetOptimizationResult(
          budgetEgp: budgetEgp,
          maxBudgetKwh: maxBudgetKwh,
          currentMeterKwh: currentMeterKwh,
          remainingKwh: remainingKwh,
          baselineReservedKwh: baselineReservedKwh,
          availableKwhForAppliances: availableKwhForAppliances,
          totalAllocatedAppliancesKwh: lockedKwh,
          totalProjectedKwh: totalProjectedKwh,
          projectedBillEgp: varBill + fixedFee,
          leftoverKwh: 0.0,
          isDeficit: true,
          deficitKwh: lockedKwh - availableKwhForAppliances,
          isAutoSmartMode: isAutoSmartMode,
          allocations: combined,
          fixedServiceFeeEgp: breakdown.fixedServiceFeeEgp,
          variableBudgetEgp: breakdown.variableBudgetEgp,
          variableBillEgp: varBill,
          essential24x7ExceedsBudget: true,
        );
      }

      // Deduct 24/7 locked kWh first, then optimize flexible appliances on the remainder.
      final flexBudgetResult = optimize(
        budgetEgp: budgetEgp,
        currentMeterKwh: currentMeterKwh + lockedKwh,
        baseline: baseline,
        appliances: flexible,
        isAutoSmartMode: isAutoSmartMode,
      );
      final flexById = <String, AllocatedApplianceResult>{
        for (final r in flexBudgetResult.allocations) r.appliance.id: r,
      };
      final combined = appliances
          .map((a) => lockedById[a.id] ?? flexById[a.id]!)
          .toList(growable: false);
      final totalAppKwh = lockedKwh + flexBudgetResult.totalAllocatedAppliancesKwh;
      final totalProjectedKwh =
          currentMeterKwh + baselineReservedKwh + totalAppKwh;
      final fixedFee = tariffConfig.fixedServiceFeeForKwh(totalProjectedKwh);
      final varBill = tariffConfig.consumptionCostForKwh(totalProjectedKwh);
      return BudgetOptimizationResult(
        budgetEgp: budgetEgp,
        maxBudgetKwh: maxBudgetKwh,
        currentMeterKwh: currentMeterKwh,
        remainingKwh: remainingKwh,
        baselineReservedKwh: baselineReservedKwh,
        availableKwhForAppliances: availableKwhForAppliances,
        totalAllocatedAppliancesKwh: totalAppKwh,
        totalProjectedKwh: totalProjectedKwh,
        projectedBillEgp: varBill + fixedFee,
        leftoverKwh: max(0.0, availableKwhForAppliances - totalAppKwh),
        isDeficit: flexBudgetResult.isDeficit,
        deficitKwh: flexBudgetResult.deficitKwh,
        isAutoSmartMode: isAutoSmartMode,
        allocations: combined,
        fixedServiceFeeEgp: breakdown.fixedServiceFeeEgp,
        variableBudgetEgp: breakdown.variableBudgetEgp,
        variableBillEgp: varBill,
      );
    }

    if (appliances.isEmpty) {
      final totalProjectedKwh = currentMeterKwh + baselineReservedKwh;
      final projectedFixedFee = tariffConfig.fixedServiceFeeForKwh(totalProjectedKwh);
      final projectedVariableBill = tariffConfig.consumptionCostForKwh(totalProjectedKwh);
      return BudgetOptimizationResult(
        budgetEgp: budgetEgp,
        maxBudgetKwh: maxBudgetKwh,
        currentMeterKwh: currentMeterKwh,
        remainingKwh: remainingKwh,
        baselineReservedKwh: baselineReservedKwh,
        availableKwhForAppliances: availableKwhForAppliances,
        totalAllocatedAppliancesKwh: 0.0,
        totalProjectedKwh: totalProjectedKwh,
        projectedBillEgp: projectedVariableBill + projectedFixedFee,
        leftoverKwh: availableKwhForAppliances,
        isDeficit: false,
        deficitKwh: 0.0,
        isAutoSmartMode: isAutoSmartMode,
        allocations: const [],
        fixedServiceFeeEgp: breakdown.fixedServiceFeeEgp,
        variableBudgetEgp: breakdown.variableBudgetEgp,
        variableBillEgp: projectedVariableBill,
      );
    }

    final totalCapacityUnits = ((availableKwhForAppliances + 1e-3) * scale).floor();
    final weights = appliances
        .map((a) => max(1, (a.kwhPerUnit * scale).round()))
        .toList();

    final minRequiredCapacity = appliances
        .mapIndexed((i, a) => a.minUnits * weights[i])
        .sum();

    if (minRequiredCapacity > totalCapacityUnits) {
      return _solveDeficitMinUnits(
        budgetEgp: budgetEgp,
        maxBudgetKwh: maxBudgetKwh,
        currentMeterKwh: currentMeterKwh,
        remainingKwh: remainingKwh,
        baselineReservedKwh: baselineReservedKwh,
        availableKwhForAppliances: availableKwhForAppliances,
        totalCapacityUnits: totalCapacityUnits,
        appliances: appliances,
        weights: weights,
        isAutoSmartMode: isAutoSmartMode,
      );
    }

    final variableCapacity = totalCapacityUnits - minRequiredCapacity;
    final n = appliances.length;

    var prevDp = List<double>.filled(variableCapacity + 1, 0.0);
    final choices = List.generate(
      n,
      (_) => List<int>.filled(variableCapacity + 1, 0),
    );

    for (var i = 0; i < n; i++) {
      final appliance = appliances[i];
      final w = weights[i];
      final minU = appliance.minUnits;
      final maxVariableUnits = max(0, appliance.maxUnits - minU);

      final utilities = List<double>.generate(maxVariableUnits + 1, (v) {
        if (v == 0) return 0.0;
        if (!isAutoSmartMode) {
          final rankWeight = pow(n - appliance.userRank + 1, 2).toDouble();
          return v * rankWeight;
        }
        return appliance.category.weight *
            (sqrt(minU + v) - sqrt(minU.toDouble()));
      });

      final currentDp = List<double>.filled(variableCapacity + 1, 0.0);
      for (var c = 0; c <= variableCapacity; c++) {
        var bestVal = -1.0;
        var bestV = 0;

        for (var v = 0; v <= maxVariableUnits; v++) {
          final requiredWeight = v * w;
          if (requiredWeight > c) break;

          final val = prevDp[c - requiredWeight] + utilities[v];
          if (val > bestVal) {
            bestVal = val;
            bestV = v;
          }
        }

        currentDp[c] = bestVal < 0.0 ? 0.0 : bestVal;
        choices[i][c] = bestV;
      }

      prevDp = currentDp;
    }

    var remainingC = variableCapacity;
    final allocatedUnits = List<int>.filled(n, 0);
    for (var i = n - 1; i >= 0; i--) {
      final v = choices[i][remainingC];
      allocatedUnits[i] = appliances[i].minUnits + v;
      remainingC = max(0, remainingC - (v * weights[i]));
    }

    final allocations = appliances
        .mapIndexed(
          (i, a) => AllocatedApplianceResult(
            appliance: a,
            allocatedUnits: allocatedUnits[i],
            allocatedKwh: allocatedUnits[i] * a.kwhPerUnit,
          ),
        )
        .toList();

    final totalAllocatedAppliancesKwh = allocations.sumBy((a) => a.allocatedKwh);
    final totalProjectedKwh =
        currentMeterKwh + baselineReservedKwh + totalAllocatedAppliancesKwh;
    final leftoverKwh =
        max(0.0, availableKwhForAppliances - totalAllocatedAppliancesKwh);

    final projectedFixedFee = tariffConfig.fixedServiceFeeForKwh(totalProjectedKwh);
    final projectedVariableBill = tariffConfig.consumptionCostForKwh(totalProjectedKwh);

    return BudgetOptimizationResult(
      budgetEgp: budgetEgp,
      maxBudgetKwh: maxBudgetKwh,
      currentMeterKwh: currentMeterKwh,
      remainingKwh: remainingKwh,
      baselineReservedKwh: baselineReservedKwh,
      availableKwhForAppliances: availableKwhForAppliances,
      totalAllocatedAppliancesKwh: totalAllocatedAppliancesKwh,
      totalProjectedKwh: totalProjectedKwh,
      projectedBillEgp: projectedVariableBill + projectedFixedFee,
      leftoverKwh: leftoverKwh,
      isDeficit: false,
      deficitKwh: 0.0,
      isAutoSmartMode: isAutoSmartMode,
      allocations: List.unmodifiable(allocations),
      fixedServiceFeeEgp: breakdown.fixedServiceFeeEgp,
      variableBudgetEgp: breakdown.variableBudgetEgp,
      variableBillEgp: projectedVariableBill,
    );
  }

  BudgetOptimizationResult _solveDeficitMinUnits({
    required double budgetEgp,
    required double maxBudgetKwh,
    required double currentMeterKwh,
    required double remainingKwh,
    required double baselineReservedKwh,
    required double availableKwhForAppliances,
    required int totalCapacityUnits,
    required List<OptimizerAppliance> appliances,
    required List<int> weights,
    required bool isAutoSmartMode,
  }) {
    final n = appliances.length;
    final sortedIndices = List<int>.generate(n, (i) => i)
      ..sort((a, b) {
        if (isAutoSmartMode) {
          return appliances[b].category.weight.compareTo(
            appliances[a].category.weight,
          );
        }
        return appliances[a].userRank.compareTo(appliances[b].userRank);
      });

    var remainingC = totalCapacityUnits;
    final allocated = List<int>.filled(n, 0);

    for (final idx in sortedIndices) {
      final w = weights[idx];
      final neededUnits = appliances[idx].minUnits;
      if (neededUnits > 0 && remainingC >= w) {
        final possibleUnits = min(neededUnits, remainingC ~/ w);
        allocated[idx] = possibleUnits;
        remainingC -= possibleUnits * w;
      }
    }

    final allocations = appliances
        .mapIndexed(
          (i, a) => AllocatedApplianceResult(
            appliance: a,
            allocatedUnits: allocated[i],
            allocatedKwh: allocated[i] * a.kwhPerUnit,
          ),
        )
        .toList();

    final totalAllocatedKwh = allocations.sumBy((a) => a.allocatedKwh);
    final totalRequestedMinKwh = appliances.sumBy((a) => a.minUnits * a.kwhPerUnit);
    final totalProjectedKwh =
        currentMeterKwh + baselineReservedKwh + totalAllocatedKwh;

    final projectedFixedFee = tariffConfig.fixedServiceFeeForKwh(totalProjectedKwh);
    final projectedVariableBill = tariffConfig.consumptionCostForKwh(totalProjectedKwh);
    final breakdown = tariffConfig.decomposeBudget(budgetEgp);

    return BudgetOptimizationResult(
      budgetEgp: budgetEgp,
      maxBudgetKwh: maxBudgetKwh,
      currentMeterKwh: currentMeterKwh,
      remainingKwh: remainingKwh,
      baselineReservedKwh: baselineReservedKwh,
      availableKwhForAppliances: availableKwhForAppliances,
      totalAllocatedAppliancesKwh: totalAllocatedKwh,
      totalProjectedKwh: totalProjectedKwh,
      projectedBillEgp: projectedVariableBill + projectedFixedFee,
      leftoverKwh: max(0.0, availableKwhForAppliances - totalAllocatedKwh),
      isDeficit: true,
      deficitKwh: max(0.0, totalRequestedMinKwh - availableKwhForAppliances),
      isAutoSmartMode: isAutoSmartMode,
      allocations: List.unmodifiable(allocations),
      fixedServiceFeeEgp: breakdown.fixedServiceFeeEgp,
      variableBudgetEgp: breakdown.variableBudgetEgp,
      variableBillEgp: projectedVariableBill,
    );
  }
}

BudgetOptimizationResult _isolateOptimize(_OptimizeRequest req) {
  return ExactEnergyOptimizerService(tariffConfig: req.tariffConfig).optimize(
    budgetEgp: req.budgetEgp,
    currentMeterKwh: req.currentMeterKwh,
    baseline: req.baseline,
    appliances: req.appliances,
    isAutoSmartMode: req.isAutoSmartMode,
  );
}
