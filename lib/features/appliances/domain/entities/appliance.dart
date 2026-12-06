import 'appliance_category.dart';

/// An appliance profile and its supplied estimated monthly metrics.
///
/// Consumption and cost values are provided by the data source. This entity
/// does not calculate them from the operating schedule or tariff.
final class Appliance {
  const Appliance({
    required this.id,
    required this.name,
    required this.category,
    required this.ratedPowerWatts,
    required this.monthlyConsumptionKwh,
    required this.monthlyEstimatedCostEgp,
    this.operatingHoursPerDay,
    this.operatingDaysPerMonth,
    this.usageDescription,
    this.efficiencyLabel,
    this.specification,
    this.warningMessage,
    this.ratedVoltageVolts,
    this.ratedCurrentAmperes,
    this.powerFactor,
    this.quantity = 1,
    this.isLed = true,
    this.standbyPowerWatts,
    this.notes,
  }) : assert(id != ''),
       assert(name != ''),
       assert(ratedPowerWatts > 0),
       assert(operatingHoursPerDay == null || operatingHoursPerDay >= 0),
       assert(operatingHoursPerDay == null || operatingHoursPerDay <= 24),
       assert(operatingDaysPerMonth == null || operatingDaysPerMonth >= 1),
       assert(operatingDaysPerMonth == null || operatingDaysPerMonth <= 31),
       assert(monthlyConsumptionKwh >= 0),
       assert(monthlyEstimatedCostEgp >= 0),
       assert(ratedVoltageVolts == null || ratedVoltageVolts > 0),
       assert(ratedCurrentAmperes == null || ratedCurrentAmperes > 0),
       assert(powerFactor == null || (powerFactor >= 0 && powerFactor <= 1)),
       assert(quantity > 0),
       assert(standbyPowerWatts == null || standbyPowerWatts >= 0);

  final String id;
  final String name;
  final ApplianceCategory category;
  final double ratedPowerWatts;
  final double? operatingHoursPerDay;
  final int? operatingDaysPerMonth;
  final double monthlyConsumptionKwh;
  final double monthlyEstimatedCostEgp;
  final String? usageDescription;
  final String? efficiencyLabel;
  final String? specification;
  final String? warningMessage;

  /// Optional electrical details included by SRS FR-APP-001/004.
  final double? ratedVoltageVolts;
  final double? ratedCurrentAmperes;
  final double? powerFactor;

  /// Number of identical appliances represented by this profile.
  final int quantity;

  /// Whether a lighting appliance uses LED bulbs (vs. standard incandescent/CFL).
  final bool isLed;

  /// Optional standby rating described by SRS FR-APP-005.
  final double? standbyPowerWatts;
  final String? notes;
}
