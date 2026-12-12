import '../entities/analytics_dashboard_data.dart';

/// Provides the data snapshot required by the Analytics screen.
abstract interface class AnalyticsRepository {
  Future<AnalyticsDashboardData> getDashboardData();
}
