import '../../domain/entities/analytics_dashboard_data.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../datasources/analytics_demo_data_source.dart';

/// Demo implementation of [AnalyticsRepository].
final class DemoAnalyticsRepository implements AnalyticsRepository {
  const DemoAnalyticsRepository({required this.dataSource});

  final AnalyticsDemoDataSource dataSource;

  @override
  Future<AnalyticsDashboardData> getDashboardData() => dataSource.getDashboardData();
}
