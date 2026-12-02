import '../entities/appliance_dashboard_data.dart';

/// Retrieves appliance profiles without exposing their underlying data source.
abstract interface class ApplianceRepository {
  Future<ApplianceDashboardData> getDashboardData();
}
