import '../../domain/entities/settings_dashboard_data.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_demo_data_source.dart';

/// Demo implementation of [SettingsRepository].
final class DemoSettingsRepository implements SettingsRepository {
  const DemoSettingsRepository({required this.dataSource});

  final SettingsDemoDataSource dataSource;

  @override
  Future<SettingsDashboardData> getDashboardData() => dataSource.getDashboardData();
}
