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
    this.voltage = 220.0,
    this.quantity = 1,
    this.isLed = true,
    this.notes,
    this.id,
  }) : assert(name != ''),
       assert(powerWatts >= 1 && powerWatts <= 10000),
       assert(voltage >= 50 && voltage <= 500),
       assert(quantity >= 1 && quantity <= 100),
       assert(operatingHoursPerDay >= 0 && operatingHoursPerDay <= 24),
       assert(operatingDaysPerMonth >= 1 && operatingDaysPerMonth <= 31);

  /// Existing identifier in edit mode; null for a new appliance draft.
  final String? id;
  final String name;
  final ApplianceCategory category;
  final double powerWatts;
  final double voltage;
  final int quantity;
  final bool isLed;
  final double operatingHoursPerDay;
  final int operatingDaysPerMonth;
  final String? notes;
}
