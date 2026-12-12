import '../entities/tariff_management_data.dart';

abstract interface class TariffManagementRepository {
  Future<TariffManagementData> getTariffManagementData();
}
