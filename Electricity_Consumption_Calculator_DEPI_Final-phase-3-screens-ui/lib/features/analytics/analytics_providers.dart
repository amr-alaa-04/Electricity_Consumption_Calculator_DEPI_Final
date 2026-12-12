import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/datasources/analytics_demo_data_source.dart';
import 'data/repositories/demo_analytics_repository.dart';
import 'domain/entities/analytics_dashboard_data.dart';
import 'domain/repositories/analytics_repository.dart';

/// Composition boundary for the current Analytics data source.
final analyticsDemoDataSourceProvider = Provider<AnalyticsDemoDataSource>(
  (ref) => const AnalyticsDemoDataSource(),
);

/// Presentation-facing repository dependency.
final analyticsRepositoryProvider = Provider<AnalyticsRepository>(
  (ref) => DemoAnalyticsRepository(
    dataSource: ref.watch(analyticsDemoDataSourceProvider),
  ),
);

/// Loads the Analytics screen data through its domain repository contract.
final analyticsDashboardDataProvider = FutureProvider<AnalyticsDashboardData>(
  (ref) => ref.watch(analyticsRepositoryProvider).getDashboardData(),
);
