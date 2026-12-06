import 'dart:math';

import 'models/appliance.dart';
import 'models/household_baseline.dart';
import 'models/optimization_result.dart';
import 'models/tariff_config.dart';

/// 100% Offline Exact Bounded Knapsack Dynamic Programming Optimizer
/// with 4-Layer Household Energy Model and Egyptian Progressive Tariff Inversion.
class ExactEnergyOptimizer {
  final TariffConfig tariffConfig;

  /// Scale factor for DP matrix: 20 discrete units per 1.0 kWh (0.05 kWh precision).
  /// This ensures fine-grained precision for short appliance cycles (kettles, irons, microwaves).
  static const int scale = 20;

  const ExactEnergyOptimizer({
    this.tariffConfig = TariffConfig.defaultEgyptianResidential,
  });

  /// Runs the full 4-layer household optimization:
  /// Layer 1: Always-on baseline (fridges, routers, vampire load)
  /// Layer 2: Small daily electronics (active lamps, phones, laptops)
  /// Layer 3 & 4: Controllable appliances (hourly & cycle-based)
  OptimizationResult optimize({
    required double budgetEgp,
    required double currentMeterKwh,
    required HouseholdBaseline baseline,
    required List<ControllableAppliance> appliances,
    required bool isAutoSmartMode,
  }) {
    // 1. Layer 0 & Tariff Inversion:
    // Convert monthly budget in EGP into maximum permitted monthly kWh
    final maxBudgetKwh = tariffConfig.budgetToMaxKwh(budgetEgp);
    final remainingKwh = max(0.0, maxBudgetKwh - currentMeterKwh);

    // 2. Layer 1 & 2: Calculate reserved household baseline
    final baselineReservedKwh = baseline.baselineReservedKwh;

    // Check baseline deficit: if remaining kWh cannot even cover baseline load
    if (remainingKwh < baselineReservedKwh) {
      return OptimizationResult.baselineDeficit(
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

    if (appliances.isEmpty) {
      final totalProjectedKwh = currentMeterKwh + baselineReservedKwh;
      return OptimizationResult(
        budgetEgp: budgetEgp,
        maxBudgetKwh: maxBudgetKwh,
        currentMeterKwh: currentMeterKwh,
        remainingKwh: remainingKwh,
        baselineReservedKwh: baselineReservedKwh,
        availableKwhForAppliances: availableKwhForAppliances,
        totalAllocatedAppliancesKwh: 0.0,
        totalProjectedKwh: totalProjectedKwh,
        projectedBillEgp: tariffConfig.kwhToCost(totalProjectedKwh),
        leftoverKwh: availableKwhForAppliances,
        isDeficit: false,
        deficitKwh: 0.0,
        isAutoSmartMode: isAutoSmartMode,
        allocations: const [],
      );
    }

    // 3. Integer DP Knapsack Setup
    final totalCapacityUnits = (availableKwhForAppliances * scale).floor();

    // Calculate discrete integer weight w_i (each unit is 0.05 kWh) for each appliance
    final weights = appliances.map((a) {
      final w = (a.kwhPerUnit * scale).round();
      return max(1, w); // clamp to at least 1 unit to prevent zero-weight infinite loops
    }).toList();

    // Check sum of minimum required units
    int minRequiredCapacity = 0;
    for (int i = 0; i < appliances.length; i++) {
      minRequiredCapacity += appliances[i].minUnits * weights[i];
    }

    // If even minimum units exceed available capacity, handle deficit gracefully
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

    // 4. Bounded Knapsack DP with Variable Units
    // Variable capacity after reserving all minUnits:
    final variableCapacity = totalCapacityUnits - minRequiredCapacity;
    final n = appliances.length;

    // dp[c] stores the maximum objective value with variable capacity c
    List<double> prevDp = List<double>.filled(variableCapacity + 1, 0.0);
    // choices[i][c] stores the number of variable units allocated to appliance i at capacity c
    List<List<int>> choices = List.generate(
      n,
      (_) => List<int>.filled(variableCapacity + 1, 0),
    );

    // Precompute utility functions for each appliance
    for (int i = 0; i < n; i++) {
      final appliance = appliances[i];
      final w = weights[i];
      final minU = appliance.minUnits;
      final maxU = appliance.maxUnits;
      final maxVariableUnits = max(0, maxU - minU);

      // Mode-specific utility evaluation:
      // Manual Mode: rankWeight = pow(totalAppliances - userRank + 1, 2)
      // Smart Auto Mode: categoryWeight * (sqrt(totalUnits) - sqrt(baseUnits))
      final utilities = List<double>.generate(maxVariableUnits + 1, (v) {
        if (v == 0) return 0.0;
        if (!isAutoSmartMode) {
          final rankWeight = pow(n - appliance.userRank + 1, 2).toDouble();
          return v * rankWeight;
        } else {
          final catWeight = appliance.category.weight;
          return catWeight * (sqrt(minU + v) - sqrt(minU.toDouble()));
        }
      });

      List<double> currentDp = List<double>.filled(variableCapacity + 1, 0.0);

      for (int c = 0; c <= variableCapacity; c++) {
        double bestVal = -1.0;
        int bestV = 0;

        for (int v = 0; v <= maxVariableUnits; v++) {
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

    // 5. Backtracking to reconstruct optimal unit allocation
    int remainingC = variableCapacity;
    final allocatedUnits = List<int>.filled(n, 0);

    for (int i = n - 1; i >= 0; i--) {
      final v = choices[i][remainingC];
      allocatedUnits[i] = appliances[i].minUnits + v;
      remainingC -= v * weights[i];
      if (remainingC < 0) remainingC = 0;
    }

    // 6. Build final allocations and summarize results
    double totalAllocatedAppliancesKwh = 0.0;
    final allocations = <AllocatedAppliance>[];

    for (int i = 0; i < n; i++) {
      final appliance = appliances[i];
      final units = allocatedUnits[i];
      final kwh = units * appliance.kwhPerUnit;
      totalAllocatedAppliancesKwh += kwh;

      allocations.add(AllocatedAppliance(
        appliance: appliance,
        allocatedUnits: units,
        allocatedKwh: kwh,
      ));
    }

    final totalProjectedKwh =
        currentMeterKwh + baselineReservedKwh + totalAllocatedAppliancesKwh;
    final leftoverKwh =
        max(0.0, availableKwhForAppliances - totalAllocatedAppliancesKwh);
    final projectedBillEgp = tariffConfig.kwhToCost(totalProjectedKwh);

    return OptimizationResult(
      budgetEgp: budgetEgp,
      maxBudgetKwh: maxBudgetKwh,
      currentMeterKwh: currentMeterKwh,
      remainingKwh: remainingKwh,
      baselineReservedKwh: baselineReservedKwh,
      availableKwhForAppliances: availableKwhForAppliances,
      totalAllocatedAppliancesKwh: totalAllocatedAppliancesKwh,
      totalProjectedKwh: totalProjectedKwh,
      projectedBillEgp: projectedBillEgp,
      leftoverKwh: leftoverKwh,
      isDeficit: false,
      deficitKwh: 0.0,
      isAutoSmartMode: isAutoSmartMode,
      allocations: allocations,
    );
  }

  /// Handles edge case where sum of minUnits exceeds available capacity.
  /// Allocates greedy minimum units based on priority/category until capacity is depleted,
  /// marking isDeficit = true.
  OptimizationResult _solveDeficitMinUnits({
    required double budgetEgp,
    required double maxBudgetKwh,
    required double currentMeterKwh,
    required double remainingKwh,
    required double baselineReservedKwh,
    required double availableKwhForAppliances,
    required int totalCapacityUnits,
    required List<ControllableAppliance> appliances,
    required List<int> weights,
    required bool isAutoSmartMode,
  }) {
    final n = appliances.length;
    final sortedIndices = List<int>.generate(n, (i) => i);

    // Sort appliances: by category weight (smart auto) or userRank (manual)
    sortedIndices.sort((a, b) {
      if (isAutoSmartMode) {
        return appliances[b].category.weight.compareTo(appliances[a].category.weight);
      } else {
        return appliances[a].userRank.compareTo(appliances[b].userRank);
      }
    });

    int remainingC = totalCapacityUnits;
    final allocated = List<int>.filled(n, 0);

    for (final idx in sortedIndices) {
      final app = appliances[idx];
      final w = weights[idx];
      final neededUnits = app.minUnits;

      if (neededUnits > 0 && remainingC >= w) {
        final possibleUnits = min(neededUnits, remainingC ~/ w);
        allocated[idx] = possibleUnits;
        remainingC -= possibleUnits * w;
      }
    }

    double totalAllocatedKwh = 0.0;
    double totalRequestedMinKwh = 0.0;
    final allocations = <AllocatedAppliance>[];

    for (int i = 0; i < n; i++) {
      final app = appliances[i];
      final units = allocated[i];
      final kwh = units * app.kwhPerUnit;
      totalAllocatedKwh += kwh;
      totalRequestedMinKwh += app.minUnits * app.kwhPerUnit;

      allocations.add(AllocatedAppliance(
        appliance: app,
        allocatedUnits: units,
        allocatedKwh: kwh,
      ));
    }

    final deficitKwh = max(0.0, totalRequestedMinKwh - availableKwhForAppliances);
    final totalProjectedKwh = currentMeterKwh + baselineReservedKwh + totalAllocatedKwh;

    return OptimizationResult(
      budgetEgp: budgetEgp,
      maxBudgetKwh: maxBudgetKwh,
      currentMeterKwh: currentMeterKwh,
      remainingKwh: remainingKwh,
      baselineReservedKwh: baselineReservedKwh,
      availableKwhForAppliances: availableKwhForAppliances,
      totalAllocatedAppliancesKwh: totalAllocatedKwh,
      totalProjectedKwh: totalProjectedKwh,
      projectedBillEgp: tariffConfig.kwhToCost(totalProjectedKwh),
      leftoverKwh: max(0.0, availableKwhForAppliances - totalAllocatedKwh),
      isDeficit: true,
      deficitKwh: deficitKwh,
      isAutoSmartMode: isAutoSmartMode,
      allocations: allocations,
    );
  }
}
