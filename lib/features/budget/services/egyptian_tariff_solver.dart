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

  factory TariffBracket.fromJson(Map<String, dynamic> json) => TariffBracket(
    fromKwh: (json['from_kwh'] as num).toDouble(),
    toKwh: json['to_kwh'] == null
        ? double.infinity
        : (json['to_kwh'] as num).toDouble(),
    ratePerKwh: (json['rate_per_kwh'] as num).toDouble(),
    customerServiceCharge:
        (json['customer_service_charge'] as num?)?.toDouble() ?? 0.0,
  );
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
    for (var i = 0; i < tariffTiers.length; i++) {
      final t = tariffTiers[i];
      final fallbackFee = i < defaultTiers.length
          ? defaultTiers[i].customerServiceCharge
          : defaultTiers.last.customerServiceCharge;
      brackets.add(
        TariffBracket(
          fromKwh: (t.rangeStartKwh ?? 0).toDouble(),
          toKwh: t.rangeEndKwh == null ? double.infinity : t.rangeEndKwh!.toDouble(),
          ratePerKwh: t.rateEgpPerKwh,
          customerServiceCharge: fallbackFee,
        ),
      );
    }
    return EgyptianTariffSolver(tiers: List.unmodifiable(brackets));
  }

  /// Returns the 1-based tier index for [kwh].
  int tierIndexForKwh(double kwh) {
    if (kwh <= 0.0 || tiers.isEmpty) return 0;
    for (var i = 0; i < tiers.length; i++) {
      if (kwh <= tiers[i].toKwh) return i;
    }
    return tiers.length - 1;
  }

  /// Returns the fixed monthly customer service fee (EGP) for [kwh] from [tiers].
  double fixedServiceFeeForKwh(double kwh) {
    if (kwh <= 0.0 || tiers.isEmpty) return 0.0;
    return tiers[tierIndexForKwh(kwh)].customerServiceCharge;
  }

  /// Computes only the variable energy consumption cost (excluding fixed service fees)
  /// using the active [tiers] rates.
  double consumptionCostForKwh(double kwh) {
    if (kwh <= 0.0 || tiers.isEmpty) return 0.0;

    if (tiers.length >= 7) {
      if (kwh <= 100.0) {
        final tier1Kwh = kwh > 50.0 ? 50.0 : kwh;
        var cost = tier1Kwh * tiers[0].ratePerKwh;
        if (kwh > 50.0) {
          cost += (kwh - 50.0) * tiers[1].ratePerKwh;
        }
        return cost;
      }
      if (kwh <= 650.0) {
        if (kwh <= 200.0) return kwh * tiers[2].ratePerKwh;
        if (kwh <= 350.0) {
          return (200.0 * tiers[2].ratePerKwh) + ((kwh - 200.0) * tiers[3].ratePerKwh);
        }
        return (200.0 * tiers[2].ratePerKwh) +
            (150.0 * tiers[3].ratePerKwh) +
            ((kwh - 350.0) * tiers[4].ratePerKwh);
      }
      if (kwh <= 1000.0) return kwh * tiers[5].ratePerKwh;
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
    if (kwh <= 0.0) return 0.0;
    return consumptionCostForKwh(kwh) + fixedServiceFeeForKwh(kwh);
  }

  /// Piecewise/binary-search inverse solver: converts `totalBudgetEgp` into
  /// the maximum allowed kWh such that `ConsumptionCost(kWh) + FixedFee(kWh) <= totalBudgetEgp`.
  double budgetToMaxKwh(double budgetEgp) {
    if (budgetEgp <= 0.0) return 0.0;
    final firstRate = tiers.isNotEmpty ? tiers.first.ratePerKwh : 0.68;
    if (budgetEgp <= 1.0) return budgetEgp / firstRate;

    var low = 0.0;
    var high = 50000.0;

    while (kwhToCost(high) < budgetEgp) {
      high *= 2.0;
      if (high > 1000000.0) break;
    }

    for (var i = 0; i < 60; i++) {
      final mid = (low + high) / 2.0;
      final cost = kwhToCost(mid);

      if ((cost - budgetEgp).abs() < 0.001) {
        return mid;
      }
      if (cost < budgetEgp) {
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
    if (totalBudgetEgp <= 0.0) {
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
