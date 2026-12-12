import 'package:electricity_consumption_calculator/features/appliances/appliances_providers.dart';
import 'package:electricity_consumption_calculator/features/appliances/data/repositories/demo_appliance_repository.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/entities/appliance_dashboard_data.dart';
import 'package:electricity_consumption_calculator/features/appliances/data/datasources/appliance_demo_data_source.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/repositories/appliance_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('providers expose the repository and its appliance records', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(applianceRepositoryProvider), isA<DemoApplianceRepository>());
    expect(container.read(applianceRepositoryProvider), isA<ApplianceRepository>());

    final data = await container.read(appliancesProvider.future);

    expect(data.appliances, hasLength(5));
    expect(data.appliances.first.name, 'Living-room AC');
    expect(data.summary.efficiencyPercent, 84);
  });

  test('appliance provider uses an overridden repository', () async {
    final data = await const ApplianceDemoDataSource().getDashboardData();
    final container = ProviderContainer(
      overrides: [
        applianceRepositoryProvider.overrideWithValue(
          _StubApplianceRepository(data),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(await container.read(appliancesProvider.future), same(data));
  });
}

class _StubApplianceRepository implements ApplianceRepository {
  const _StubApplianceRepository(this.data);

  final ApplianceDashboardData data;

  @override
  Future<ApplianceDashboardData> getDashboardData() async => data;
}
