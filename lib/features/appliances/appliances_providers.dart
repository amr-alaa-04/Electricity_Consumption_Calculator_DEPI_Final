import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/datasources/appliance_demo_data_source.dart';
import 'data/repositories/demo_appliance_repository.dart';
import 'domain/entities/appliance_dashboard_data.dart';
import 'domain/repositories/appliance_repository.dart';

/// Composition boundary for the current Appliances data source.
final applianceDemoDataSourceProvider = Provider<ApplianceDemoDataSource>(
  (ref) => const ApplianceDemoDataSource(),
);

/// Presentation-facing repository dependency.
final applianceRepositoryProvider = Provider<ApplianceRepository>(
  (ref) => DemoApplianceRepository(
    dataSource: ref.watch(applianceDemoDataSourceProvider),
  ),
);

/// Loads appliance profiles through the domain repository contract.
final appliancesProvider = FutureProvider<ApplianceDashboardData>(
  (ref) => ref.watch(applianceRepositoryProvider).getDashboardData(),
);
