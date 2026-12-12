import 'appliance_category.dart';

/// Validated, unsaved appliance form values returned to the presentation owner.
///
/// A draft intentionally contains no calculated consumption or cost values.
final class ApplianceFormDraft {
  const ApplianceFormDraft({
    required this.name,
    required this.category,
    required this.powerWatts,
    required this.operatingHoursPerDay,
    required this.operatingDaysPerMonth,
    this.id,
  }) : assert(name != ''),
       assert(powerWatts >= 1 && powerWatts <= 10000),
       assert(operatingHoursPerDay >= 0 && operatingHoursPerDay <= 24),
       assert(operatingDaysPerMonth >= 1 && operatingDaysPerMonth <= 31);

  /// Existing identifier in edit mode; null for a new appliance draft.
  final String? id;
  final String name;
  final ApplianceCategory category;
  final double powerWatts;
  final double operatingHoursPerDay;
  final int operatingDaysPerMonth;
}
