import 'dart:math';

import 'package:dartx/dartx.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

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

  /// Zero-assumption baseline when no hidden/unregistered appliances are assumed.
  const HouseholdBaselineModel.zero({this.remainingDaysInMonth = 30})
      : fridgesCount = 0,
        routersCount = 0,
        activeLampsCount = 0,
        lampWatt = 0.0,
        lampHoursPerDay = 0.0,
        phonesCount = 0,
        laptopsCount = 0,
        standbyVampireLoadKwhPerDay = 0.0;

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
    double? projectedBillEgp,
    double fixedServiceFeeEgp = 0.0,
    double variableBudgetEgp = 0.0,
    double variableBillEgp = 0.0,
  }) {
    final deficitKwh = (baselineReservedKwh - remainingKwh).clamp(0.0, double.infinity);
    final totalProjectedKwh = currentMeterKwh + baselineReservedKwh;
    return BudgetOptimizationResult(
      budgetEgp: budgetEgp,
      maxBudgetKwh: maxBudgetKwh,
      currentMeterKwh: currentMeterKwh,
      remainingKwh: remainingKwh,
      baselineReservedKwh: baselineReservedKwh,
      availableKwhForAppliances: 0.0,
      totalAllocatedAppliancesKwh: 0.0,
      totalProjectedKwh: totalProjectedKwh,
      projectedBillEgp: projectedBillEgp ?? budgetEgp,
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
      fixedServiceFeeEgp: fixedServiceFeeEgp,
      variableBudgetEgp: variableBudgetEgp,
      variableBillEgp: variableBillEgp,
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
    this.useIsolate = true,
  });

  final EgyptianTariffSolver tariffConfig;
  final bool useIsolate;

  /// Scale factor for DP matrix: 20 discrete units per 1.0 kWh (0.05 kWh precision).
  static const int scale = 20;

  bool get _shouldUseIsolate {
    if (!useIsolate) return false;
    try {
      return !SchedulerBinding.instance.runtimeType.toString().contains('Test');
    } catch (_) {
      return true;
    }
  }

  /// Runs the OR solver asynchronously in a background isolate so the UI never stutters.
  Future<BudgetOptimizationResult> optimizeAsync({
    required double budgetEgp,
    required double currentMeterKwh,
    required HouseholdBaselineModel baseline,
    required List<OptimizerAppliance> appliances,
    required bool isAutoSmartMode,
  }) {
    if (!_shouldUseIsolate || appliances.isEmpty) {
      return Future<BudgetOptimizationResult>.value(
        optimize(
          budgetEgp: budgetEgp,
          currentMeterKwh: currentMeterKwh,
          baseline: baseline,
          appliances: appliances,
          isAutoSmartMode: isAutoSmartMode,
        ),
      );
    }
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

  /// Maximum discrete capacity slots for DP matrix to bound memory & CPU.
  static const int maxDpCapacityUnits = 4000;

  /// Synchronous entrypoint (useful for deterministic unit tests).
  BudgetOptimizationResult optimize({
    required double budgetEgp,
    required double currentMeterKwh,
    required HouseholdBaselineModel baseline,
    required List<OptimizerAppliance> appliances,
    required bool isAutoSmartMode,
  }) {
    final safeBudgetEgp =
        budgetEgp.isFinite && budgetEgp > 0 ? budgetEgp : 0.0;
    final safeCurrentMeterKwh =
        currentMeterKwh.isFinite && currentMeterKwh > 0 ? currentMeterKwh : 0.0;
    final rawBaseline = baseline.baselineReservedKwh;
    final baselineReservedKwh =
        rawBaseline.isFinite && rawBaseline > 0 ? rawBaseline : 0.0;

    final breakdown = tariffConfig.decomposeBudget(safeBudgetEgp);
    final maxBudgetKwh = breakdown.maxAllowedKwh;
    final remainingKwh = max(0.0, maxBudgetKwh - safeCurrentMeterKwh);

    if (remainingKwh + 1e-6 < baselineReservedKwh) {
      final totalProjectedKwh = safeCurrentMeterKwh + baselineReservedKwh;
      final projectedVarBill =
          tariffConfig.consumptionCostForKwh(totalProjectedKwh);
      final projectedFixedFee =
          tariffConfig.fixedServiceFeeForKwh(totalProjectedKwh);
      return BudgetOptimizationResult.baselineDeficit(
        budgetEgp: safeBudgetEgp,
        maxBudgetKwh: maxBudgetKwh,
        currentMeterKwh: safeCurrentMeterKwh,
        remainingKwh: remainingKwh,
        baselineReservedKwh: baselineReservedKwh,
        isAutoSmartMode: isAutoSmartMode,
        appliances: appliances,
        projectedBillEgp: projectedVarBill + projectedFixedFee,
        fixedServiceFeeEgp: breakdown.fixedServiceFeeEgp,
        variableBudgetEgp: breakdown.variableBudgetEgp,
        variableBillEgp: projectedVarBill,
      );
    }

    final availableKwhForAppliances =
        max(0.0, remainingKwh - baselineReservedKwh);

    if (appliances.isEmpty) {
      final totalProjectedKwh = safeCurrentMeterKwh + baselineReservedKwh;
      final projectedFixedFee =
          tariffConfig.fixedServiceFeeForKwh(totalProjectedKwh);
      final projectedVariableBill =
          tariffConfig.consumptionCostForKwh(totalProjectedKwh);
      return BudgetOptimizationResult(
        budgetEgp: safeBudgetEgp,
        maxBudgetKwh: maxBudgetKwh,
        currentMeterKwh: safeCurrentMeterKwh,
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

    // Separate locked 24/7 appliances by original index (safe even on duplicate IDs).
    final lockedIndices = <int>[];
    final flexibleIndices = <int>[];
    var lockedKwh = 0.0;
    for (var i = 0; i < appliances.length; i++) {
      final a = appliances[i];
      if (a.isEssential24x7) {
        lockedIndices.add(i);
        final safeMax = max(0, a.maxUnits);
        final safeKwh =
            a.kwhPerUnit.isFinite && a.kwhPerUnit > 0 ? a.kwhPerUnit : 0.0;
        lockedKwh += safeMax * safeKwh;
      } else {
        flexibleIndices.add(i);
      }
    }

    if (lockedIndices.isNotEmpty &&
        lockedKwh > availableKwhForAppliances + 1e-6) {
      final combined = List<AllocatedApplianceResult>.generate(
        appliances.length,
        (i) {
          final a = appliances[i];
          if (a.isEssential24x7) {
            final safeMax = max(0, a.maxUnits);
            final safeKwh =
                a.kwhPerUnit.isFinite && a.kwhPerUnit > 0 ? a.kwhPerUnit : 0.0;
            return AllocatedApplianceResult(
              appliance: a,
              allocatedUnits: safeMax,
              allocatedKwh: safeMax * safeKwh,
            );
          }
          return AllocatedApplianceResult(
            appliance: a,
            allocatedUnits: 0,
            allocatedKwh: 0.0,
          );
        },
        growable: false,
      );
      final totalProjectedKwh =
          safeCurrentMeterKwh + baselineReservedKwh + lockedKwh;
      final fixedFee = tariffConfig.fixedServiceFeeForKwh(totalProjectedKwh);
      final varBill = tariffConfig.consumptionCostForKwh(totalProjectedKwh);
      return BudgetOptimizationResult(
        budgetEgp: safeBudgetEgp,
        maxBudgetKwh: maxBudgetKwh,
        currentMeterKwh: safeCurrentMeterKwh,
        remainingKwh: remainingKwh,
        baselineReservedKwh: baselineReservedKwh,
        availableKwhForAppliances: availableKwhForAppliances,
        totalAllocatedAppliancesKwh: lockedKwh,
        totalProjectedKwh: totalProjectedKwh,
        projectedBillEgp: varBill + fixedFee,
        leftoverKwh: 0.0,
        isDeficit: true,
        deficitKwh: max(0.0, lockedKwh - availableKwhForAppliances),
        isAutoSmartMode: isAutoSmartMode,
        allocations: List.unmodifiable(combined),
        fixedServiceFeeEgp: breakdown.fixedServiceFeeEgp,
        variableBudgetEgp: breakdown.variableBudgetEgp,
        variableBillEgp: varBill,
        essential24x7ExceedsBudget: true,
      );
    }

    final availableForFlexible =
        max(0.0, availableKwhForAppliances - lockedKwh);
    final flexibleAppliances = [
      for (final idx in flexibleIndices) appliances[idx],
    ];

    final flexSolve = _solveFlexible(
      availableKwh: availableForFlexible,
      appliances: flexibleAppliances,
      isAutoSmartMode: isAutoSmartMode,
    );

    final finalAllocations = List<AllocatedApplianceResult?>.filled(
      appliances.length,
      null,
    );
    for (final idx in lockedIndices) {
      final a = appliances[idx];
      final safeMax = max(0, a.maxUnits);
      final safeKwh =
          a.kwhPerUnit.isFinite && a.kwhPerUnit > 0 ? a.kwhPerUnit : 0.0;
      finalAllocations[idx] = AllocatedApplianceResult(
        appliance: a,
        allocatedUnits: safeMax,
        allocatedKwh: safeMax * safeKwh,
      );
    }
    for (var j = 0; j < flexibleIndices.length; j++) {
      finalAllocations[flexibleIndices[j]] = flexSolve.allocations[j];
    }

    final resolved = finalAllocations
        .map((e) => e!)
        .toList(growable: false);
    final totalAllocatedAppliancesKwh =
        resolved.sumBy((a) => a.allocatedKwh);
    final totalProjectedKwh =
        safeCurrentMeterKwh + baselineReservedKwh + totalAllocatedAppliancesKwh;
    final leftoverKwh =
        max(0.0, availableKwhForAppliances - totalAllocatedAppliancesKwh);
    final projectedFixedFee =
        tariffConfig.fixedServiceFeeForKwh(totalProjectedKwh);
    final projectedVariableBill =
        tariffConfig.consumptionCostForKwh(totalProjectedKwh);

    return BudgetOptimizationResult(
      budgetEgp: safeBudgetEgp,
      maxBudgetKwh: maxBudgetKwh,
      currentMeterKwh: safeCurrentMeterKwh,
      remainingKwh: remainingKwh,
      baselineReservedKwh: baselineReservedKwh,
      availableKwhForAppliances: availableKwhForAppliances,
      totalAllocatedAppliancesKwh: totalAllocatedAppliancesKwh,
      totalProjectedKwh: totalProjectedKwh,
      projectedBillEgp: projectedVariableBill + projectedFixedFee,
      leftoverKwh: leftoverKwh,
      isDeficit: flexSolve.isDeficit,
      deficitKwh: flexSolve.deficitKwh,
      isAutoSmartMode: isAutoSmartMode,
      allocations: List.unmodifiable(resolved),
      fixedServiceFeeEgp: breakdown.fixedServiceFeeEgp,
      variableBudgetEgp: breakdown.variableBudgetEgp,
      variableBillEgp: projectedVariableBill,
    );
  }

  ({
    List<AllocatedApplianceResult> allocations,
    bool isDeficit,
    double deficitKwh,
  }) _solveFlexible({
    required double availableKwh,
    required List<OptimizerAppliance> appliances,
    required bool isAutoSmartMode,
  }) {
    if (appliances.isEmpty) {
      return (
        allocations: const <AllocatedApplianceResult>[],
        isDeficit: false,
        deficitKwh: 0.0,
      );
    }

    final safeMaxUnits = <int>[
      for (final a in appliances) max(0, a.maxUnits),
    ];
    final safeMinUnits = <int>[
      for (var i = 0; i < appliances.length; i++)
        appliances[i].minUnits.clamp(0, safeMaxUnits[i]),
    ];
    final safeKwhPerUnit = <double>[
      for (final a in appliances)
        a.kwhPerUnit.isFinite && a.kwhPerUnit > 0 ? a.kwhPerUnit : 0.0,
    ];

    // O(n) short-circuit when total requested maximum fits comfortably in budget.
    var totalMaxKwh = 0.0;
    for (var i = 0; i < appliances.length; i++) {
      totalMaxKwh += safeMaxUnits[i] * safeKwhPerUnit[i];
    }
    if (totalMaxKwh <= availableKwh + 1e-6) {
      return (
        allocations: List<AllocatedApplianceResult>.generate(
          appliances.length,
          (i) => AllocatedApplianceResult(
            appliance: appliances[i],
            allocatedUnits: safeMaxUnits[i],
            allocatedKwh: safeMaxUnits[i] * safeKwhPerUnit[i],
          ),
          growable: false,
        ),
        isDeficit: false,
        deficitKwh: 0.0,
      );
    }

    // Separate zero-energy items (allocate max units for free without consuming DP slots).
    final allocatedUnits = List<int>.filled(appliances.length, 0);
    final dpIndices = <int>[];
    for (var i = 0; i < appliances.length; i++) {
      if (safeKwhPerUnit[i] <= 0.0 || safeMaxUnits[i] <= 0) {
        allocatedUnits[i] = safeMaxUnits[i];
      } else {
        dpIndices.add(i);
      }
    }

    if (dpIndices.isEmpty) {
      return (
        allocations: List<AllocatedApplianceResult>.generate(
          appliances.length,
          (i) => AllocatedApplianceResult(
            appliance: appliances[i],
            allocatedUnits: allocatedUnits[i],
            allocatedKwh: allocatedUnits[i] * safeKwhPerUnit[i],
          ),
          growable: false,
        ),
        isDeficit: false,
        deficitKwh: 0.0,
      );
    }

    // Adaptive DP scale to cap matrix width at maxDpCapacityUnits.
    var effectiveScale = scale.toDouble();
    if (availableKwh * effectiveScale > maxDpCapacityUnits) {
      effectiveScale = maxDpCapacityUnits / availableKwh;
    }

    final totalCapacityUnits =
        max(0, ((availableKwh + 1e-6) * effectiveScale).floor());
    final dpN = dpIndices.length;
    // Use ceil() so discretization never over-allocates beyond availableKwh.
    final weights = List<int>.generate(
      dpN,
      (k) => max(1, (safeKwhPerUnit[dpIndices[k]] * effectiveScale).ceil()),
      growable: false,
    );

    var minRequiredCapacity = 0;
    for (var k = 0; k < dpN; k++) {
      minRequiredCapacity += safeMinUnits[dpIndices[k]] * weights[k];
    }

    if (minRequiredCapacity > totalCapacityUnits) {
      // Greedy min-units deficit fallback sorted by priority.
      final order = List<int>.generate(dpN, (k) => k)
        ..sort((a, b) {
          final appA = appliances[dpIndices[a]];
          final appB = appliances[dpIndices[b]];
          if (isAutoSmartMode) {
            return appB.category.weight.compareTo(appA.category.weight);
          }
          return appA.userRank.compareTo(appB.userRank);
        });

      var remainingC = totalCapacityUnits;
      for (final k in order) {
        final origIdx = dpIndices[k];
        final w = weights[k];
        final needed = safeMinUnits[origIdx];
        if (needed > 0 && remainingC >= w) {
          final possible = min(needed, remainingC ~/ w);
          allocatedUnits[origIdx] = possible;
          remainingC -= possible * w;
        }
      }

      var totalRequestedMinKwh = 0.0;
      for (var i = 0; i < appliances.length; i++) {
        totalRequestedMinKwh += safeMinUnits[i] * safeKwhPerUnit[i];
      }

      return (
        allocations: List<AllocatedApplianceResult>.generate(
          appliances.length,
          (i) => AllocatedApplianceResult(
            appliance: appliances[i],
            allocatedUnits: allocatedUnits[i],
            allocatedKwh: allocatedUnits[i] * safeKwhPerUnit[i],
          ),
          growable: false,
        ),
        isDeficit: true,
        deficitKwh: max(0.0, totalRequestedMinKwh - availableKwh),
      );
    }

    // Densely re-rank flexible appliances so arbitrary/gapped/large userRanks
    // never invert priority when squared.
    final distinctRanks =
        dpIndices.map((idx) => appliances[idx].userRank).toSet().toList()
          ..sort();
    final rankCount = distinctRanks.length;

    final variableCapacity = totalCapacityUnits - minRequiredCapacity;
    var prevDp = List<double>.filled(variableCapacity + 1, 0.0);
    final choices = List.generate(
      dpN,
      (_) => List<int>.filled(variableCapacity + 1, 0),
    );

    for (var k = 0; k < dpN; k++) {
      final origIdx = dpIndices[k];
      final appliance = appliances[origIdx];
      final w = weights[k];
      final minU = safeMinUnits[origIdx];
      final maxVariableUnits = max(0, safeMaxUnits[origIdx] - minU);
      final denseRankIdx = distinctRanks.indexOf(appliance.userRank);
      final rankPriority = max(1, rankCount - denseRankIdx);
      final rankWeight = pow(rankPriority, 2).toDouble();

      final utilities = List<double>.generate(maxVariableUnits + 1, (v) {
        if (v == 0) return 0.0;
        if (!isAutoSmartMode) {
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
        choices[k][c] = bestV;
      }

      prevDp = currentDp;
    }

    var remainingC = variableCapacity;
    for (var k = dpN - 1; k >= 0; k--) {
      final origIdx = dpIndices[k];
      final v = choices[k][remainingC];
      allocatedUnits[origIdx] = safeMinUnits[origIdx] + v;
      remainingC = max(0, remainingC - (v * weights[k]));
    }

    return (
      allocations: List<AllocatedApplianceResult>.generate(
        appliances.length,
        (i) => AllocatedApplianceResult(
          appliance: appliances[i],
          allocatedUnits: allocatedUnits[i],
          allocatedKwh: allocatedUnits[i] * safeKwhPerUnit[i],
        ),
        growable: false,
      ),
      isDeficit: false,
      deficitKwh: 0.0,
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
