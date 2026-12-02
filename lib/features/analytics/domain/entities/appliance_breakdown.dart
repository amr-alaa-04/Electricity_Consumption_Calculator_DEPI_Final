import 'appliance_consumption.dart';

/// Monthly consumption total and its per-appliance contributions.
final class ApplianceBreakdown {
  ApplianceBreakdown({
    required this.totalMonthlyConsumptionKwh,
    required List<ApplianceConsumption> appliances,
  }) : assert(totalMonthlyConsumptionKwh >= 0),
       appliances = List.unmodifiable(appliances);

  final double totalMonthlyConsumptionKwh;
  final List<ApplianceConsumption> appliances;
}
