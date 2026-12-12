import '../../domain/entities/tariff_management_data.dart';
import '../../domain/repositories/tariff_management_repository.dart';
import '../datasources/tariff_management_demo_data_source.dart';

final class DemoTariffManagementRepository implements TariffManagementRepository {
  const DemoTariffManagementRepository({required this.dataSource});

  final TariffManagementDemoDataSource dataSource;

  @override
  Future<TariffManagementData> getTariffManagementData() => dataSource.getTariffManagementData();
}
