import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/datasources/tariff_management_demo_data_source.dart';
import 'data/repositories/demo_tariff_management_repository.dart';
import 'domain/entities/tariff_management_data.dart';
import 'domain/repositories/tariff_management_repository.dart';

final tariffManagementDemoDataSourceProvider = Provider<TariffManagementDemoDataSource>(
  (ref) => const TariffManagementDemoDataSource(),
);

final tariffManagementRepositoryProvider = Provider<TariffManagementRepository>(
  (ref) => DemoTariffManagementRepository(
    dataSource: ref.watch(tariffManagementDemoDataSourceProvider),
  ),
);

final tariffManagementDataProvider = FutureProvider<TariffManagementData>(
  (ref) => ref.watch(tariffManagementRepositoryProvider).getTariffManagementData(),
);
