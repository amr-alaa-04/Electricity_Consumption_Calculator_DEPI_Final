import 'package:flutter_test/flutter_test.dart';
import 'package:budget/features/budget_optimizer/domain/exact_energy_optimizer.dart';
import 'package:budget/features/budget_optimizer/domain/models/appliance.dart';
import 'package:budget/features/budget_optimizer/domain/models/household_baseline.dart';
import 'package:budget/features/budget_optimizer/domain/models/tariff_config.dart';

void main() {
  group('TariffConfig & Inverse Solver', () {
    final tariff = TariffConfig.defaultEgyptianResidential;

    test('Forward calculation kwhToCost matches Egyptian residential tiers', () {
      // 50 kWh: 50 * 0.68 + 1.0 service = 34 + 1 = 35.0 EGP
      expect(tariff.kwhToCost(50), closeTo(35.0, 0.01));

      // 100 kWh: 50 * 0.68 + 50 * 0.78 + 2.0 = 34 + 39 + 2 = 75.0 EGP
      expect(tariff.kwhToCost(100), closeTo(75.0, 0.01));

      // 200 kWh: 200 * 0.95 + 6.0 = 190 + 6 = 196.0 EGP
      expect(tariff.kwhToCost(200), closeTo(196.0, 0.01));
    });

    test('Inverse calculation budgetToMaxKwh returns exact max kWh for given budget', () {
      final budget = 250.0; // EGP
      final maxKwh = tariff.budgetToMaxKwh(budget);
      final costAtMaxKwh = tariff.kwhToCost(maxKwh);

      expect(costAtMaxKwh, closeTo(budget, 0.05));
      expect(maxKwh, greaterThan(200.0));
    });

    test('0 budget yields 0 kWh', () {
      expect(tariff.budgetToMaxKwh(0), equals(0.0));
    });
  });

  group('HouseholdBaseline Calculations', () {
    test('Calculates correct daily and monthly baseline consumption', () {
      const baseline = HouseholdBaseline(
        fridgesCount: 1, // 2.2
        routersCount: 1, // 0.25
        activeLampsCount: 6, // 6 * (10/1000) * 5 = 0.3
        lampWatt: 10.0,
        lampHoursPerDay: 5.0,
        phonesCount: 3, // 3 * 0.018 = 0.054
        laptopsCount: 1, // 1 * 0.18 = 0.18
        standbyVampireLoadKwhPerDay: 0.3, // 0.3
        remainingDaysInMonth: 30,
      );

      // Total daily: 2.2 + 0.25 + 0.3 + 0.054 + 0.18 + 0.3 = 3.284 kWh/day
      expect(baseline.dailyBaselineKwh, closeTo(3.284, 0.001));

      // Monthly reserved: 3.284 * 30 = 98.52 kWh
      expect(baseline.baselineReservedKwh, closeTo(98.52, 0.01));
    });
  });

  group('ExactEnergyOptimizer OR Engine', () {
    const optimizer = ExactEnergyOptimizer();

    test('Detects baseline deficit when budget is insufficient for baseline', () {
      const baseline = HouseholdBaseline(
        fridgesCount: 2, // 4.4 kWh/day -> 132 kWh/month
        remainingDaysInMonth: 30,
      );

      // Very low budget: 20 EGP -> ~28 kWh, while baseline needs >132 kWh
      final result = optimizer.optimize(
        budgetEgp: 20.0,
        currentMeterKwh: 0.0,
        baseline: baseline,
        appliances: [
          ControllableAppliance.create(
            id: 'ac',
            name: 'تكييف',
            category: ApplianceCategory.comfort,
            behavior: LoadBehavior.hourly,
            powerWatt: 1500,
            maxUnits: 60,
          )
        ],
        isAutoSmartMode: true,
      );

      expect(result.isDeficit, isTrue);
      expect(result.baselineReservedKwh, greaterThan(result.remainingKwh));
      expect(result.allocations.first.allocatedUnits, equals(0));
    });

    test('Manual Priority Mode allocates top priority appliance first', () {
      const baseline = HouseholdBaseline(
        fridgesCount: 0,
        routersCount: 0,
        activeLampsCount: 0,
        phonesCount: 0,
        laptopsCount: 0,
        standbyVampireLoadKwhPerDay: 0.0,
        remainingDaysInMonth: 30,
      );

      // Budget provides approx 100 kWh
      final budget = 75.0; // yields ~100 kWh

      final appliances = [
        ControllableAppliance.create(
          id: 'ac_p1',
          name: 'تكييف الصالة',
          category: ApplianceCategory.comfort,
          behavior: LoadBehavior.hourly,
          powerWatt: 1000, // 1 kWh per hour
          userRank: 1, // Highest priority
          maxUnits: 80,
        ),
        ControllableAppliance.create(
          id: 'tv_p2',
          name: 'شاشة التلفزيون',
          category: ApplianceCategory.leisure,
          behavior: LoadBehavior.hourly,
          powerWatt: 1000, // 1 kWh per hour
          userRank: 2, // Lower priority
          maxUnits: 80,
        ),
      ];

      final result = optimizer.optimize(
        budgetEgp: budget,
        currentMeterKwh: 0.0,
        baseline: baseline,
        appliances: appliances,
        isAutoSmartMode: false, // Manual Mode
      );

      expect(result.isDeficit, isFalse);
      // Priority 1 appliance should get up to its max units (80 hrs = 80 kWh)
      final acAlloc = result.allocations.firstWhere((a) => a.appliance.id == 'ac_p1');
      final tvAlloc = result.allocations.firstWhere((a) => a.appliance.id == 'tv_p2');

      expect(acAlloc.allocatedUnits, equals(80));
      // Remaining ~20 kWh goes to tv
      expect(tvAlloc.allocatedUnits, closeTo(20, 1));
    });

    test('Smart Auto Mode balances utility across categories using diminishing marginal returns', () {
      const baseline = HouseholdBaseline(
        fridgesCount: 0,
        routersCount: 0,
        activeLampsCount: 0,
        phonesCount: 0,
        laptopsCount: 0,
        standbyVampireLoadKwhPerDay: 0.0,
      );

      // Sufficient budget
      final budget = 150.0;

      final appliances = [
        ControllableAppliance.create(
          id: 'heater',
          name: 'سخان مياه',
          category: ApplianceCategory.essential, // weight 10.0
          behavior: LoadBehavior.hourly,
          powerWatt: 1000,
          maxUnits: 60,
        ),
        ControllableAppliance.create(
          id: 'ac',
          name: 'تكييف',
          category: ApplianceCategory.comfort, // weight 6.0
          behavior: LoadBehavior.hourly,
          powerWatt: 1000,
          maxUnits: 60,
        ),
        ControllableAppliance.create(
          id: 'tv',
          name: 'تلفزيون',
          category: ApplianceCategory.leisure, // weight 3.0
          behavior: LoadBehavior.hourly,
          powerWatt: 1000,
          maxUnits: 60,
        ),
      ];

      final result = optimizer.optimize(
        budgetEgp: budget,
        currentMeterKwh: 0.0,
        baseline: baseline,
        appliances: appliances,
        isAutoSmartMode: true,
      );

      expect(result.isDeficit, isFalse);
      final heaterAlloc = result.allocations.firstWhere((a) => a.appliance.id == 'heater');
      final acAlloc = result.allocations.firstWhere((a) => a.appliance.id == 'ac');
      final tvAlloc = result.allocations.firstWhere((a) => a.appliance.id == 'tv');

      // Because of diminishing marginal utility and category weights:
      // Essential (10.0) gets more units than Comfort (6.0), which gets more than Leisure (3.0)
      // but all get non-zero allocations (no starvation)!
      expect(heaterAlloc.allocatedUnits, greaterThan(0));
      expect(acAlloc.allocatedUnits, greaterThan(0));
      expect(tvAlloc.allocatedUnits, greaterThan(0));
      expect(heaterAlloc.allocatedUnits, greaterThanOrEqualTo(acAlloc.allocatedUnits));
      expect(acAlloc.allocatedUnits, greaterThanOrEqualTo(tvAlloc.allocatedUnits));
    });
  });
}
