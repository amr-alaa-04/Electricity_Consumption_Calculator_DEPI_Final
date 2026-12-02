/// Stable appliance category for localizing and identifying a breakdown row.
enum AnalyticsApplianceType {
  livingRoomAirConditioner,
  refrigerator,
  waterHeater,
  washingMachine,
  lightingAndTv,
}

/// Monthly energy and cost contribution for one appliance category.
final class ApplianceConsumption {
  const ApplianceConsumption({
    required this.type,
    required this.name,
    required this.monthlyConsumptionKwh,
    required this.estimatedCostEgp,
    required this.sharePercent,
    this.specification,
  }) : assert(name != ''),
       assert(monthlyConsumptionKwh >= 0),
       assert(estimatedCostEgp >= 0),
       assert(sharePercent >= 0 && sharePercent <= 100);

  final AnalyticsApplianceType type;
  final String name;
  final String? specification;
  final double monthlyConsumptionKwh;
  final double estimatedCostEgp;
  final double sharePercent;
}
