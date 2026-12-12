import '../entities/settings_dashboard_data.dart';

/// Provides the read-only account data needed by the Settings screen.
abstract interface class SettingsRepository {
  Future<SettingsDashboardData> getDashboardData();
}
