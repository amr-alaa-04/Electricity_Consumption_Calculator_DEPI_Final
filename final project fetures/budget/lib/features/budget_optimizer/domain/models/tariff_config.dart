import 'dart:convert';

/// A tier bracket in the electricity tariff structure.
class TariffTier {
  final double fromKwh;
  final double toKwh; // Use double.infinity for unbounded top tier
  final double ratePerKwh; // in EGP
  final double customerServiceCharge; // in EGP

  const TariffTier({
    required this.fromKwh,
    required this.toKwh,
    required this.ratePerKwh,
    this.customerServiceCharge = 0.0,
  });

  Map<String, dynamic> toJson() => {
        'from_kwh': fromKwh,
        'to_kwh': toKwh.isInfinite ? null : toKwh,
        'rate_per_kwh': ratePerKwh,
        'customer_service_charge': customerServiceCharge,
      };

  factory TariffTier.fromJson(Map<String, dynamic> json) {
    return TariffTier(
      fromKwh: (json['from_kwh'] as num).toDouble(),
      toKwh: json['to_kwh'] == null
          ? double.infinity
          : (json['to_kwh'] as num).toDouble(),
      ratePerKwh: (json['rate_per_kwh'] as num).toDouble(),
      customerServiceCharge:
          (json['customer_service_charge'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Egyptian Electricity Tariff Configuration and Inverse Solver.
class TariffConfig {
  final int version;
  final String name;
  final List<TariffTier> tiers;

  const TariffConfig({
    required this.version,
    required this.name,
    required this.tiers,
  });

  /// Standard Egyptian Residential Electricity Tariff (2024-2026 residential brackets).
  /// Brackets:
  /// 1. 0 - 50 kWh: 0.68 EGP / kWh + 1.0 EGP service
  /// 2. 51 - 100 kWh: 0.78 EGP / kWh + 2.0 EGP service
  /// 3. 0 - 200 kWh: 0.95 EGP / kWh + 6.0 EGP service (if total > 100)
  /// 4. 201 - 350 kWh: 1.55 EGP / kWh + 11.0 EGP service
  /// 5. 351 - 650 kWh: 1.95 EGP / kWh + 15.0 EGP service
  /// 6. 0 - 1000 kWh: 2.10 EGP / kWh + 25.0 EGP service (if total > 650)
  /// 7. > 1000 kWh: 2.23 EGP / kWh + 40.0 EGP service
  static const TariffConfig defaultEgyptianResidential = TariffConfig(
    version: 202401,
    name: 'Egyptian Residential Electricity Tariff 2024/2025',
    tiers: [
      TariffTier(fromKwh: 0, toKwh: 50, ratePerKwh: 0.68, customerServiceCharge: 1.0),
      TariffTier(fromKwh: 50, toKwh: 100, ratePerKwh: 0.78, customerServiceCharge: 2.0),
      TariffTier(fromKwh: 100, toKwh: 200, ratePerKwh: 0.95, customerServiceCharge: 6.0),
      TariffTier(fromKwh: 200, toKwh: 350, ratePerKwh: 1.55, customerServiceCharge: 11.0),
      TariffTier(fromKwh: 350, toKwh: 650, ratePerKwh: 1.95, customerServiceCharge: 15.0),
      TariffTier(fromKwh: 650, toKwh: 1000, ratePerKwh: 2.10, customerServiceCharge: 25.0),
      TariffTier(fromKwh: 1000, toKwh: double.infinity, ratePerKwh: 2.23, customerServiceCharge: 40.0),
    ],
  );

  /// Computes monthly total bill in EGP for a given monthly consumption in kWh
  /// following Egyptian progressive electricity calculation rules.
  double kwhToCost(double kwh) {
    if (kwh <= 0.0) return 0.0;

    double energyCost = 0.0;
    double serviceFee = 0.0;

    if (kwh <= 100.0) {
      // Bracket 1: 0 - 50 kWh @ 0.68
      final tier1Kwh = kwh > 50.0 ? 50.0 : kwh;
      energyCost += tier1Kwh * 0.68;

      // Bracket 2: 51 - 100 kWh @ 0.78
      if (kwh > 50.0) {
        final tier2Kwh = kwh - 50.0;
        energyCost += tier2Kwh * 0.78;
        serviceFee = 2.0;
      } else {
        serviceFee = 1.0;
      }
    } else if (kwh <= 650.0) {
      // If consumption is between 101 and 650 kWh, the first 200 kWh are billed at 0.95
      if (kwh <= 200.0) {
        energyCost = kwh * 0.95;
        serviceFee = 6.0;
      } else if (kwh <= 350.0) {
        energyCost = (200.0 * 0.95) + ((kwh - 200.0) * 1.55);
        serviceFee = 11.0;
      } else {
        energyCost = (200.0 * 0.95) + (150.0 * 1.55) + ((kwh - 350.0) * 1.95);
        serviceFee = 15.0;
      }
    } else if (kwh <= 1000.0) {
      // If consumption exceeds 650 kWh up to 1000 kWh, billed from 0 to total at 2.10
      energyCost = kwh * 2.10;
      serviceFee = 25.0;
    } else {
      // Exceeds 1000 kWh: billed from 0 to total at 2.23
      energyCost = kwh * 2.23;
      serviceFee = 40.0;
    }

    return energyCost + serviceFee;
  }

  /// Tariff Inverse Solver: converts a monthly budget in EGP into the maximum
  /// allowed kWh using high-precision monotonic binary search (tolerance < 0.005 kWh).
  double budgetToMaxKwh(double budgetEgp) {
    if (budgetEgp <= 0.0) return 0.0;

    // Minimum bill with service charge
    if (budgetEgp <= 1.0) {
      return budgetEgp / 0.68;
    }

    double low = 0.0;
    double high = 50000.0; // Reasonable upper bound for residential monthly usage (50,000 kWh)

    // Ensure high bound covers the budget
    while (kwhToCost(high) < budgetEgp) {
      high *= 2.0;
      if (high > 1000000.0) break;
    }

    // Binary search to find max kWh such that kwhToCost(kwh) <= budgetEgp
    for (int i = 0; i < 60; i++) {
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

  Map<String, dynamic> toJson() => {
        'version': version,
        'name': name,
        'tiers': tiers.map((t) => t.toJson()).toList(),
      };

  factory TariffConfig.fromJson(Map<String, dynamic> json) {
    final tiersList = (json['tiers'] as List<dynamic>?)
            ?.map((e) => TariffTier.fromJson(e as Map<String, dynamic>))
            .toList() ??
        defaultEgyptianResidential.tiers;

    return TariffConfig(
      version: json['version'] as int? ?? 1,
      name: json['name'] as String? ?? 'Egyptian Residential Tariff',
      tiers: tiersList,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory TariffConfig.fromJsonString(String source) =>
      TariffConfig.fromJson(jsonDecode(source) as Map<String, dynamic>);
}
