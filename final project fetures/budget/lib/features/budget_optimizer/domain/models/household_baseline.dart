import 'dart:convert';

/// Represents Layer 1 & Layer 2 household baseline energy consumption:
/// Always-on essentials (fridges, router, vampire load) and small daily electronics (lighting, phones, laptops).
class HouseholdBaseline {
  final int fridgesCount; // 2.2 kWh/day each
  final int routersCount; // 0.25 kWh/day each
  final int activeLampsCount; // count * (avgWatt / 1000) * hoursPerDay
  final double lampWatt; // average Watt per lamp (default: 10.0 W)
  final double lampHoursPerDay; // average on-hours per day (default: 5.0 hrs)
  final int phonesCount; // 0.018 kWh/day each
  final int laptopsCount; // 0.18 kWh/day each
  final double standbyVampireLoadKwhPerDay; // 0.1 to 0.5 kWh/day (default: 0.3)
  final int remainingDaysInMonth; // days remaining in current billing cycle

  const HouseholdBaseline({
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

  /// Constants per unit per day in kWh
  static const double kwhPerFridgeDay = 2.2;
  static const double kwhPerRouterDay = 0.25;
  static const double kwhPerPhoneDay = 0.018;
  static const double kwhPerLaptopDay = 0.18;

  /// Daily breakdown in kWh
  double get fridgesDailyKwh => fridgesCount * kwhPerFridgeDay;
  double get routersDailyKwh => routersCount * kwhPerRouterDay;
  double get lampsDailyKwh =>
      activeLampsCount * (lampWatt / 1000.0) * lampHoursPerDay;
  double get phonesDailyKwh => phonesCount * kwhPerPhoneDay;
  double get laptopsDailyKwh => laptopsCount * kwhPerLaptopDay;
  double get standbyDailyKwh => standbyVampireLoadKwhPerDay;

  /// Total combined daily baseline consumption in kWh
  double get dailyBaselineKwh =>
      fridgesDailyKwh +
      routersDailyKwh +
      lampsDailyKwh +
      phonesDailyKwh +
      laptopsDailyKwh +
      standbyDailyKwh;

  /// Total reserved baseline consumption for the remaining days of the month in kWh
  double get baselineReservedKwh => dailyBaselineKwh * remainingDaysInMonth;

  HouseholdBaseline copyWith({
    int? fridgesCount,
    int? routersCount,
    int? activeLampsCount,
    double? lampWatt,
    double? lampHoursPerDay,
    int? phonesCount,
    int? laptopsCount,
    double? standbyVampireLoadKwhPerDay,
    int? remainingDaysInMonth,
  }) {
    return HouseholdBaseline(
      fridgesCount: fridgesCount ?? this.fridgesCount,
      routersCount: routersCount ?? this.routersCount,
      activeLampsCount: activeLampsCount ?? this.activeLampsCount,
      lampWatt: lampWatt ?? this.lampWatt,
      lampHoursPerDay: lampHoursPerDay ?? this.lampHoursPerDay,
      phonesCount: phonesCount ?? this.phonesCount,
      laptopsCount: laptopsCount ?? this.laptopsCount,
      standbyVampireLoadKwhPerDay:
          standbyVampireLoadKwhPerDay ?? this.standbyVampireLoadKwhPerDay,
      remainingDaysInMonth: remainingDaysInMonth ?? this.remainingDaysInMonth,
    );
  }

  Map<String, dynamic> toJson() => {
        'fridges_count': fridgesCount,
        'routers_count': routersCount,
        'active_lamps_count': activeLampsCount,
        'lamp_watt': lampWatt,
        'lamp_hours_per_day': lampHoursPerDay,
        'phones_count': phonesCount,
        'laptops_count': laptopsCount,
        'standby_vampire_load': standbyVampireLoadKwhPerDay,
        'remaining_days_in_month': remainingDaysInMonth,
      };

  factory HouseholdBaseline.fromJson(Map<String, dynamic> json) {
    return HouseholdBaseline(
      fridgesCount: json['fridges_count'] as int? ?? 1,
      routersCount: json['routers_count'] as int? ?? 1,
      activeLampsCount: json['active_lamps_count'] as int? ?? 5,
      lampWatt: (json['lamp_watt'] as num?)?.toDouble() ?? 10.0,
      lampHoursPerDay:
          (json['lamp_hours_per_day'] as num?)?.toDouble() ?? 5.0,
      phonesCount: json['phones_count'] as int? ?? 2,
      laptopsCount: json['laptops_count'] as int? ?? 1,
      standbyVampireLoadKwhPerDay:
          (json['standby_vampire_load'] as num?)?.toDouble() ?? 0.3,
      remainingDaysInMonth: json['remaining_days_in_month'] as int? ?? 30,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory HouseholdBaseline.fromJsonString(String source) =>
      HouseholdBaseline.fromJson(jsonDecode(source) as Map<String, dynamic>);
}
