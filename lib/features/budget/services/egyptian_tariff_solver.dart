import 'dart:convert';
import 'dart:math';

import '../../tariff_management/domain/entities/tariff_tier.dart';

/// A single tier bracket in the Egyptian residential electricity tariff structure.
class TariffBracket {
  const TariffBracket({
    required this.fromKwh,
    required this.toKwh,
    required this.ratePerKwh,
    this.customerServiceCharge = 0.0,
  });

  final double fromKwh;
  final double toKwh;
  final double ratePerKwh;
  final double customerServiceCharge;

  Map<String, dynamic> toJson() => {
    'from_kwh': fromKwh,
    'to_kwh': toKwh.isInfinite ? null : toKwh,
    'rate_per_kwh': ratePerKwh,
    'customer_service_charge': customerServiceCharge,
  };

  factory TariffBracket.fromJson(Map<String, dynamic> json) {
    final fromRaw = json['from_kwh'];
    final toRaw = json['to_kwh'];
    final rateRaw = json['rate_per_kwh'];
    final feeRaw = json['customer_service_charge'];
    final fromKwh = fromRaw is num
        ? fromRaw.toDouble()
        : double.tryParse(fromRaw?.toString() ?? '') ?? 0.0;
    final toKwh = toRaw == null || toRaw.toString().toLowerCase() == 'infinity'
        ? double.infinity
        : (toRaw is num
              ? toRaw.toDouble()
              : double.tryParse(toRaw.toString()) ?? double.infinity);
    final ratePerKwh = rateRaw is num
        ? rateRaw.toDouble()
        : double.tryParse(rateRaw?.toString() ?? '') ?? 0.0;
    final fee = feeRaw is num
        ? feeRaw.toDouble()
        : double.tryParse(feeRaw?.toString() ?? '') ?? 0.0;
    return TariffBracket(
      fromKwh: fromKwh.isFinite && fromKwh >= 0 ? fromKwh : 0.0,
      toKwh: toKwh.isNaN || toKwh < 0 ? double.infinity : toKwh,
      ratePerKwh: ratePerKwh.isFinite && ratePerKwh >= 0 ? ratePerKwh : 0.0,
      customerServiceCharge: fee.isFinite && fee >= 0 ? fee : 0.0,
    );
  }
}

/// Result of decomposing a monthly utility budget into Fixed Utility Fees +
/// Net Variable Consumption Budget and solving the maximum allowed kWh.
class TariffBudgetBreakdown {
  const TariffBudgetBreakdown({
    required this.totalBudgetEgp,
    required this.fixedServiceFeeEgp,
    required this.variableBudgetEgp,
    required this.maxAllowedKwh,
    required this.activeTierNumber,
  });

  final double totalBudgetEgp;
  final double fixedServiceFeeEgp;
  final double variableBudgetEgp;
  final double maxAllowedKwh;
  final int activeTierNumber;
}

/// Egyptian Residential Electricity Tariff calculator and piecewise inverse budget solver.
class EgyptianTariffSolver {
  const EgyptianTariffSolver({
    this.version = 202401,
    this.name = 'Egyptian Residential Electricity Tariff 2024/2025',
    this.tiers = defaultTiers,
  });

  final int version;
  final String name;
  final List<TariffBracket> tiers;

  static const List<TariffBracket> defaultTiers = [
    TariffBracket(fromKwh: 0, toKwh: 50, ratePerKwh: 0.68, customerServiceCharge: 1.0),
    TariffBracket(fromKwh: 50, toKwh: 100, ratePerKwh: 0.78, customerServiceCharge: 2.0),
    TariffBracket(fromKwh: 100, toKwh: 200, ratePerKwh: 0.95, customerServiceCharge: 6.0),
    TariffBracket(fromKwh: 200, toKwh: 350, ratePerKwh: 1.55, customerServiceCharge: 11.0),
    TariffBracket(fromKwh: 350, toKwh: 650, ratePerKwh: 1.95, customerServiceCharge: 15.0),
    TariffBracket(fromKwh: 650, toKwh: 1000, ratePerKwh: 2.10, customerServiceCharge: 25.0),
    TariffBracket(fromKwh: 1000, toKwh: double.infinity, ratePerKwh: 2.23, customerServiceCharge: 40.0),
  ];

  static const EgyptianTariffSolver defaultEgyptianResidential =
      EgyptianTariffSolver();

  /// Builds a solver from [TariffTier] entities managed by `tariff_management`,
  /// preserving standard Egyptian customer service fees per tier when not supplied.
  factory EgyptianTariffSolver.fromTariffTiers(List<TariffTier> tariffTiers) {
    if (tariffTiers.isEmpty) return defaultEgyptianResidential;
    final brackets = <TariffBracket>[];
    var previousEnd = 0.0;
    for (var i = 0; i < tariffTiers.length; i++) {
      final t = tariffTiers[i];
      final fallbackFee = i < defaultTiers.length
          ? defaultTiers[i].customerServiceCharge
          : defaultTiers.last.customerServiceCharge;
      final fromKwh = i == 0 ? 0.0 : previousEnd;
      final toKwh = t.rangeEndKwh == null ? double.infinity : t.rangeEndKwh!.toDouble();
      brackets.add(
        TariffBracket(
          fromKwh: fromKwh,
          toKwh: toKwh,
          ratePerKwh: t.rateEgpPerKwh.isFinite && t.rateEgpPerKwh >= 0 ? t.rateEgpPerKwh : 0.0,
          customerServiceCharge: fallbackFee,
        ),
      );
      if (toKwh.isFinite) {
        previousEnd = toKwh;
      }
    }
    return EgyptianTariffSolver(tiers: List.unmodifiable(brackets));
  }

  /// Returns the 0-based tier index for [kwh].
  int tierIndexForKwh(double kwh) {
    if (!kwh.isFinite || kwh <= 0.0 || tiers.isEmpty) return 0;
    for (var i = 0; i < tiers.length; i++) {
      if (kwh <= tiers[i].toKwh) return i;
    }
    return tiers.length - 1;
  }

  /// Returns the fixed monthly customer service fee (EGP) for [kwh] from [tiers].
  double fixedServiceFeeForKwh(double kwh) {
    if (!kwh.isFinite || kwh <= 0.0 || tiers.isEmpty) return 0.0;
    return tiers[tierIndexForKwh(kwh)].customerServiceCharge;
  }

  /// Computes only the variable energy consumption cost (excluding fixed service fees)
  /// using the active [tiers] rates.
  double consumptionCostForKwh(double kwh) {
    if (!kwh.isFinite || kwh <= 0.0 || tiers.isEmpty) return 0.0;

    if (tiers.length >= 7) {
      final t1End = tiers[0].toKwh.isFinite ? tiers[0].toKwh : 50.0;
      final t2End = tiers[1].toKwh.isFinite ? tiers[1].toKwh : 100.0;
      final t3End = tiers[2].toKwh.isFinite ? tiers[2].toKwh : 200.0;
      final t4End = tiers[3].toKwh.isFinite ? tiers[3].toKwh : 350.0;
      final t5End = tiers[4].toKwh.isFinite ? tiers[4].toKwh : 650.0;
      final t6End = tiers[5].toKwh.isFinite ? tiers[5].toKwh : 1000.0;

      if (kwh <= t2End) {
        final tier1Kwh = kwh > t1End ? t1End : kwh;
        var cost = tier1Kwh * tiers[0].ratePerKwh;
        if (kwh > t1End) {
          cost += (kwh - t1End) * tiers[1].ratePerKwh;
        }
        return cost;
      }
      if (kwh <= t5End) {
        if (kwh <= t3End) return kwh * tiers[2].ratePerKwh;
        if (kwh <= t4End) {
          return (t3End * tiers[2].ratePerKwh) + ((kwh - t3End) * tiers[3].ratePerKwh);
        }
        return (t3End * tiers[2].ratePerKwh) +
            ((t4End - t3End) * tiers[3].ratePerKwh) +
            ((kwh - t4End) * tiers[4].ratePerKwh);
      }
      if (kwh <= t6End) return kwh * tiers[5].ratePerKwh;
      return kwh * tiers[6].ratePerKwh;
    }

    // Generic progressive fallback for custom tier counts
    var remaining = kwh;
    var cost = 0.0;
    for (final bracket in tiers) {
      if (remaining <= 0.0) break;
      final span = bracket.toKwh.isInfinite
          ? remaining
          : max(0.0, bracket.toKwh - bracket.fromKwh);
      final used = min(remaining, span);
      cost += used * bracket.ratePerKwh;
      remaining -= used;
    }
    return cost;
  }

  /// Computes monthly total bill in EGP (`consumptionCost + fixedServiceFee`)
  /// following Egyptian progressive electricity calculation rules.
  double kwhToCost(double kwh) {
    if (!kwh.isFinite || kwh <= 0.0) return 0.0;
    return consumptionCostForKwh(kwh) + fixedServiceFeeForKwh(kwh);
  }

  /// Piecewise/binary-search inverse solver: converts `totalBudgetEgp` into
  /// the maximum allowed kWh such that `ConsumptionCost(kWh) + FixedFee(kWh) <= totalBudgetEgp`.
  double budgetToMaxKwh(double budgetEgp) {
    if (!budgetEgp.isFinite || budgetEgp <= 0.0 || tiers.isEmpty) return 0.0;
    final firstFee = tiers.first.customerServiceCharge;
    final firstRate = tiers.first.ratePerKwh;
    if (firstRate <= 0.0 || budgetEgp <= firstFee) return 0.0;

    // Fast analytical path for very high budgets in the linear top tier.
    if (tiers.length >= 7) {
      final topThreshold = tiers[5].toKwh.isFinite ? tiers[5].toKwh : 1000.0;
      final topTier = tiers[6];
      final minTopCost = topThreshold * topTier.ratePerKwh + topTier.customerServiceCharge;
      if (budgetEgp >= minTopCost && topTier.ratePerKwh > 0.0) {
        final analytical = (budgetEgp - topTier.customerServiceCharge) / topTier.ratePerKwh;
        if (analytical > topThreshold) return analytical;
      }
    }

    var low = 0.0;
    var high = 50000.0;

    while (kwhToCost(high) < budgetEgp) {
      high *= 2.0;
      if (high > 1e9) break;
    }

    for (var i = 0; i < 64; i++) {
      final mid = (low + high) / 2.0;
      final cost = kwhToCost(mid);

      if (cost <= budgetEgp) {
        low = mid;
      } else {
        high = mid;
      }
    }

    return low;
  }

  /// Decomposes [totalBudgetEgp] into Fixed Utility Fees + Net Variable Budget
  /// and the resulting `maxAllowedKwh`.
  TariffBudgetBreakdown decomposeBudget(double totalBudgetEgp) {
    if (!totalBudgetEgp.isFinite || totalBudgetEgp <= 0.0) {
      return const TariffBudgetBreakdown(
        totalBudgetEgp: 0.0,
        fixedServiceFeeEgp: 0.0,
        variableBudgetEgp: 0.0,
        maxAllowedKwh: 0.0,
        activeTierNumber: 1,
      );
    }

    final maxKwh = budgetToMaxKwh(totalBudgetEgp);
    final fixedFee = fixedServiceFeeForKwh(maxKwh);
    final variableBudget = max(0.0, totalBudgetEgp - fixedFee);
    final tierNum = tierIndexForKwh(maxKwh) + 1;

    return TariffBudgetBreakdown(
      totalBudgetEgp: totalBudgetEgp,
      fixedServiceFeeEgp: fixedFee,
      variableBudgetEgp: variableBudget,
      maxAllowedKwh: maxKwh,
      activeTierNumber: tierNum,
    );
  }

  String toJsonString() => jsonEncode({
    'version': version,
    'name': name,
    'tiers': tiers.map((t) => t.toJson()).toList(),
  });
}
