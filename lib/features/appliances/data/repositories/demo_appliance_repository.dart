import '../../domain/entities/appliance_dashboard_data.dart';
import '../../domain/repositories/appliance_repository.dart';
import '../datasources/appliance_demo_data_source.dart';

/// Demo implementation of [ApplianceRepository].
final class DemoApplianceRepository implements ApplianceRepository {
  const DemoApplianceRepository({required this.dataSource});

  final ApplianceDemoDataSource dataSource;

  @override
  Future<ApplianceDashboardData> getDashboardData() => dataSource.getDashboardData();
}
