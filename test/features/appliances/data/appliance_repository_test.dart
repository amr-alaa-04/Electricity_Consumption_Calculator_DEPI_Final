import 'package:electricity_consumption_calculator/features/appliances/data/datasources/appliance_demo_data_source.dart';
import 'package:electricity_consumption_calculator/features/appliances/data/repositories/demo_appliance_repository.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/entities/appliance.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/entities/appliance_category.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/entities/appliance_dashboard_data.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/repositories/appliance_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DemoApplianceRepository', () {
    const dataSource = ApplianceDemoDataSource();
    const repository = DemoApplianceRepository(dataSource: dataSource);

    test('returns all five Screen 29 appliances', () async {
      final appliances = (await repository.getDashboardData()).appliances;

      expect(appliances, hasLength(5));
      expect(appliances.map((appliance) => appliance.id), [
        'appliance-living-room-ac',
        'appliance-refrigerator',
        'appliance-water-heater',
        'appliance-washing-machine',
        'appliance-lighting-smart-tvs',
      ]);
    });

    test('preserves reference appliance fields and category assignments', () async {
      final appliances = (await repository.getDashboardData()).appliances;
      final byId = {for (final appliance in appliances) appliance.id: appliance};

      expect(byId['appliance-living-room-ac']?.name, 'Living-room AC');
      expect(byId['appliance-living-room-ac']?.category, ApplianceCategory.cooling);
      expect(byId['appliance-living-room-ac']?.ratedPowerWatts, 1500);
      expect(byId['appliance-living-room-ac']?.operatingHoursPerDay, 8);
      expect(byId['appliance-living-room-ac']?.operatingDaysPerMonth, 30);
      expect(byId['appliance-living-room-ac']?.specification, '1.5 HP');
      expect(byId['appliance-living-room-ac']?.efficiencyLabel, 'B');
      expect(
        byId['appliance-refrigerator']?.category,
        ApplianceCategory.refrigeration,
      );
      expect(
        byId['appliance-refrigerator']?.usageDescription,
        'Continuous operation (24-hour cycling)',
      );
      expect(byId['appliance-water-heater']?.category, ApplianceCategory.heating);
      expect(byId['appliance-water-heater']?.warningMessage, 'High consumption in winter');
      expect(
        byId['appliance-washing-machine']?.usageDescription,
        '4 cycles weekly (2 hours per cycle)',
      );
      expect(
        byId['appliance-washing-machine']?.operatingHoursPerDay,
        isNull,
      );
      expect(
        byId['appliance-washing-machine']?.operatingDaysPerMonth,
        isNull,
      );
      expect(
        byId['appliance-lighting-smart-tvs']?.category,
        ApplianceCategory.lighting,
      );
      expect(byId['appliance-lighting-smart-tvs']?.efficiencyLabel, 'A++');
    });

    test('keeps reference consumption and costs without calculating them', () async {
      final appliances = (await repository.getDashboardData()).appliances;

      expect(
        appliances.map((appliance) => appliance.monthlyConsumptionKwh),
        [143.6, 88.9, 47.8, 34.2, 27.5],
      );
      expect(
        appliances.map((appliance) => appliance.monthlyEstimatedCostEgp),
        [203.90, 126.20, 67.90, 48.55, 38.95],
      );
    });

    test('returns an unmodifiable collection of immutable entities', () async {
      final appliances = (await repository.getDashboardData()).appliances;

      expect(() => appliances.add(_sampleAppliance), throwsUnsupportedError);
      expect(() => appliances.removeAt(0), throwsUnsupportedError);
      expect(appliances.first.name, 'Living-room AC');
    });

    test('repository delegates to its configured data source', () async {
      final expected = await dataSource.getDashboardData();
      final source = _StubApplianceDataSource(expected);
      final injectedRepository = DemoApplianceRepository(dataSource: source);

      expect(await injectedRepository.getDashboardData(), same(expected));
      expect(injectedRepository, isA<ApplianceRepository>());
      expect(source.readCount, 1);
    });

    test('returns the reference summary without deriving it from card values', () async {
      final data = await repository.getDashboardData();

      expect(data.summary.activeApplianceCount, 5);
      expect(data.summary.efficiencyPercent, 84);
      expect(data.summary.totalMonthlyConsumptionKwh, 342);
      expect(data.summary.estimatedMonthlyCostEgp, 485.50);
      expect(data.summary.tariffTierNumber, 4);
      expect(data.summary.largestConsumerApplianceId, 'appliance-living-room-ac');
      expect(data.summary.largestConsumerSharePercent, 42);
    });
  });
}

const _sampleAppliance = Appliance(
  id: 'test',
  name: 'Test',
  category: ApplianceCategory.other,
  ratedPowerWatts: 1,
  monthlyConsumptionKwh: 0,
  monthlyEstimatedCostEgp: 0,
);

class _StubApplianceDataSource extends ApplianceDemoDataSource {
  _StubApplianceDataSource(this.data);

  final ApplianceDashboardData data;
  int readCount = 0;

  @override
  Future<ApplianceDashboardData> getDashboardData() async {
    readCount++;
    return data;
  }
}
