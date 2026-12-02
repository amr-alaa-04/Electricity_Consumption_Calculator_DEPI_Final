import '../../domain/entities/appliance_category.dart';

/// Optional known values that can be supplied by a future recognition flow.
final class ApplianceFormPrefill {
  const ApplianceFormPrefill({
    this.name,
    this.category,
    this.powerWatts,
    this.operatingHoursPerDay,
    this.operatingDaysPerMonth,
  });

  final String? name;
  final ApplianceCategory? category;
  final double? powerWatts;
  final double? operatingHoursPerDay;
  final int? operatingDaysPerMonth;
}
