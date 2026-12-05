import 'appliance.dart';
import 'appliance_management_summary.dart';

/// Data required to render the appliance management dashboard.
final class ApplianceDashboardData {
  ApplianceDashboardData({
    required List<Appliance> appliances,
    required this.summary,
  }) : appliances = List.unmodifiable(appliances);

  final List<Appliance> appliances;
  final ApplianceManagementSummary summary;
}
