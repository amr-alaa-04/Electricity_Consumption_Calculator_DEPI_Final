import 'package:electricity_consumption_calculator/features/budget/data/datasources/budget_demo_data_source.dart';
import 'package:electricity_consumption_calculator/features/budget/data/repositories/demo_budget_repository.dart';
import 'package:electricity_consumption_calculator/features/budget/domain/entities/monthly_budget.dart';
import 'package:electricity_consumption_calculator/features/budget/domain/repositories/budget_repository.dart';
import 'package:electricity_consumption_calculator/features/budget/presentation/controllers/budget_management_controller.dart';
import 'package:electricity_consumption_calculator/features/budget/services/egyptian_tariff_solver.dart';
import 'package:electricity_consumption_calculator/features/budget/services/exact_energy_optimizer_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _ThrowingOptimizerService extends ExactEnergyOptimizerService {
  const _ThrowingOptimizerService();

  @override
  Future<BudgetOptimizationResult> optimizeAsync({
    required double budgetEgp,
    required double currentMeterKwh,
    required HouseholdBaselineModel baseline,
    required List<OptimizerAppliance> appliances,
    required bool isAutoSmartMode,
  }) async {
    throw StateError('Simulated solver failure');
  }
}

class _FakeBudgetRepository implements BudgetRepository {
  @override
  Future<MonthlyBudget> getMonthlyBudget() =>
      const DemoBudgetRepository(dataSource: BudgetDemoDataSource())
          .getMonthlyBudget();
}

void main() {
  const tariff = EgyptianTariffSolver.defaultEgyptianResidential;
  const optimizer = ExactEnergyOptimizerService(tariffConfig: tariff);

  group('EgyptianTariffSolver', () {
    test('calculates exact cost across all 7 residential brackets', () {
      expect(tariff.kwhToCost(0), 0.0);
      expect(tariff.kwhToCost(-10), 0.0);
      // Tier 1: <= 50 kWh (0.68 + 1 EGP fee)
      expect(tariff.kwhToCost(40), closeTo(28.2, 1e-6));
      expect(tariff.kwhToCost(50), closeTo(35.0, 1e-6));
      // Tier 2: 51..100 kWh (cumulative 50*0.68 + (kwh-50)*0.78 + 2 EGP fee)
      expect(tariff.kwhToCost(100), closeTo(75.0, 1e-6));
      // Tier 3: 101..200 kWh (non-cumulative from 0 at 0.95 + 6 EGP fee)
      expect(tariff.kwhToCost(101), closeTo(101.95, 1e-6));
      expect(tariff.kwhToCost(200), closeTo(196.0, 1e-6));
      // Tier 4: 201..350 kWh (200*0.95 + (kwh-200)*1.55 + 11 EGP fee)
      expect(tariff.kwhToCost(300), closeTo(356.0, 1e-6));
      // Tier 5: 351..650 kWh (200*0.95 + 150*1.55 + (kwh-350)*1.95 + 15 EGP fee)
      expect(tariff.kwhToCost(500), closeTo(730.0, 1e-6));
      expect(tariff.kwhToCost(650), closeTo(1022.5, 1e-6));
      // Tier 6: 651..1000 kWh (flat 2.10 + 25 EGP fee)
      expect(tariff.kwhToCost(700), closeTo(1495.0, 1e-6));
      expect(tariff.kwhToCost(1000), closeTo(2125.0, 1e-6));
      // Tier 7: > 1000 kWh (flat 2.23 + 40 EGP fee)
      expect(tariff.kwhToCost(1200), closeTo(2716.0, 1e-6));
    });

    test('budgetToMaxKwh inverts continuous points within 0.05 kWh', () {
      const sampleKwhs = [40.0, 100.0, 200.0, 300.0, 500.0, 700.0, 1200.0];
      for (final expectedKwh in sampleKwhs) {
        final cost = tariff.kwhToCost(expectedKwh);
        final solvedKwh = tariff.budgetToMaxKwh(cost);
        expect(
          (solvedKwh - expectedKwh).abs(),
          lessThanOrEqualTo(0.05),
          reason: 'Failed at $expectedKwh kWh (cost=$cost EGP, solved=$solvedKwh)',
        );
      }
    });

    test('budgetToMaxKwh handles zero, negative, and discontinuity jumps', () {
      expect(tariff.budgetToMaxKwh(0.0), 0.0);
      expect(tariff.budgetToMaxKwh(-50.0), 0.0);

      // Jump at 100 kWh (75.0 EGP) -> 101 kWh (101.95 EGP)
      final kwhAtGap100 = tariff.budgetToMaxKwh(90.0);
      expect(kwhAtGap100, closeTo(100.0, 0.05));
      expect(tariff.kwhToCost(kwhAtGap100), lessThanOrEqualTo(90.0));

      // Jump at 650 kWh (1022.5 EGP) -> 651 kWh (1392.1 EGP)
      final kwhAtGap650 = tariff.budgetToMaxKwh(1200.0);
      expect(kwhAtGap650, closeTo(650.0, 0.05));
      expect(tariff.kwhToCost(kwhAtGap650), lessThanOrEqualTo(1200.0));
    });
  });

  group('ExactEnergyOptimizerService', () {
    const zeroBaseline = HouseholdBaselineModel(
      fridgesCount: 0,
      routersCount: 0,
      activeLampsCount: 0,
      phonesCount: 0,
      laptopsCount: 0,
      standbyVampireLoadKwhPerDay: 0.0,
      remainingDaysInMonth: 30,
    );

    test('Smart Mode prioritizes essential over comfort/leisure with diminishing returns', () {
      const essential = OptimizerAppliance(
        id: 'ess',
        name: 'Water Pump',
        category: OptimizerApplianceCategory.essential,
        behavior: OptimizerLoadBehavior.hourly,
        powerWatt: 1000,
        kwhPerUnit: 1.0,
        minUnits: 0,
        maxUnits: 10,
      );
      const comfort = OptimizerAppliance(
        id: 'comf',
        name: 'AC',
        category: OptimizerApplianceCategory.comfort,
        behavior: OptimizerLoadBehavior.hourly,
        powerWatt: 1000,
        kwhPerUnit: 1.0,
        minUnits: 0,
        maxUnits: 10,
      );
      const leisure = OptimizerAppliance(
        id: 'leis',
        name: 'Gaming PC',
        category: OptimizerApplianceCategory.leisure,
        behavior: OptimizerLoadBehavior.hourly,
        powerWatt: 1000,
        kwhPerUnit: 1.0,
        minUnits: 0,
        maxUnits: 10,
      );

      // 75 EGP -> 100 kWh total; currentMeterKwh=90 -> 10 kWh available
      final result = optimizer.optimize(
        budgetEgp: 75.0,
        currentMeterKwh: 90.0,
        baseline: zeroBaseline,
        appliances: const [leisure, comfort, essential],
        isAutoSmartMode: true,
      );

      expect(result.isDeficit, isFalse);
      expect(
        result.totalAllocatedAppliancesKwh,
        lessThanOrEqualTo(result.availableKwhForAppliances + 1e-3),
      );

      final essUnits = result.allocations
          .firstWhere((a) => a.appliance.id == 'ess')
          .allocatedUnits;
      final comfUnits = result.allocations
          .firstWhere((a) => a.appliance.id == 'comf')
          .allocatedUnits;
      final leisUnits = result.allocations
          .firstWhere((a) => a.appliance.id == 'leis')
          .allocatedUnits;

      expect(essUnits, greaterThan(comfUnits));
      expect(comfUnits, greaterThanOrEqualTo(leisUnits));
      // Diminishing returns: comfort should still get at least 1 unit rather than all 10 going to essential
      expect(comfUnits, greaterThanOrEqualTo(1));
    });

    test('Manual Rank Mode strictly respects userRank order', () {
      const rank1 = OptimizerAppliance(
        id: 'r1',
        name: 'Rank 1',
        category: OptimizerApplianceCategory.leisure,
        behavior: OptimizerLoadBehavior.hourly,
        powerWatt: 1000,
        kwhPerUnit: 2.0,
        maxUnits: 3,
        userRank: 1,
      );
      const rank2 = OptimizerAppliance(
        id: 'r2',
        name: 'Rank 2',
        category: OptimizerApplianceCategory.essential,
        behavior: OptimizerLoadBehavior.hourly,
        powerWatt: 1000,
        kwhPerUnit: 2.0,
        maxUnits: 3,
        userRank: 2,
      );

      // 10.0 kWh available (exact 75.0 EGP boundary -> 200 DP units) -> Rank 1 takes 3*2=6 kWh first, Rank 2 gets 2*2=4 kWh
      final result = optimizer.optimize(
        budgetEgp: 75.0,
        currentMeterKwh: 90.0,
        baseline: zeroBaseline,
        appliances: const [rank2, rank1],
        isAutoSmartMode: false,
      );

      final r1 = result.allocations.firstWhere((a) => a.appliance.id == 'r1');
      final r2 = result.allocations.firstWhere((a) => a.appliance.id == 'r2');
      expect(r1.allocatedUnits, 3);
      expect(r2.allocatedUnits, 2);
    });

    test('Deficit Fallback handles minRequiredCapacity > totalCapacityUnits', () {
      const a1 = OptimizerAppliance(
        id: 'a1',
        name: 'Essential',
        category: OptimizerApplianceCategory.essential,
        behavior: OptimizerLoadBehavior.hourly,
        powerWatt: 1000,
        kwhPerUnit: 2.0,
        minUnits: 4, // 8 kWh min
        maxUnits: 6,
      );
      const a2 = OptimizerAppliance(
        id: 'a2',
        name: 'Leisure',
        category: OptimizerApplianceCategory.leisure,
        behavior: OptimizerLoadBehavior.hourly,
        powerWatt: 1000,
        kwhPerUnit: 2.0,
        minUnits: 4, // 8 kWh min -> total min 16 kWh > 10 kWh available
        maxUnits: 6,
      );

      final result = optimizer.optimize(
        budgetEgp: 75.0,
        currentMeterKwh: 90.0,
        baseline: zeroBaseline,
        appliances: const [a2, a1],
        isAutoSmartMode: true,
      );

      expect(result.isDeficit, isTrue);
      expect(result.deficitKwh, closeTo(6.0, 0.01));
      expect(
        result.allocations.firstWhere((a) => a.appliance.id == 'a1').allocatedUnits,
        4,
      );
      expect(
        result.allocations.firstWhere((a) => a.appliance.id == 'a2').allocatedUnits,
        1,
      );
    });

    test('Edge cases: zero/negative budget, meter > max, empty list, duplicate rank, tiny kwhPerUnit', () {
      const sampleAppliance = OptimizerAppliance(
        id: 'app1',
        name: 'Lamp',
        category: OptimizerApplianceCategory.essential,
        behavior: OptimizerLoadBehavior.hourly,
        powerWatt: 10,
        kwhPerUnit: 0.01, // < 0.025 -> clamped to weight=1
        maxUnits: 5,
        userRank: 1,
      );
      const dupRank = OptimizerAppliance(
        id: 'app2',
        name: 'Router',
        category: OptimizerApplianceCategory.comfort,
        behavior: OptimizerLoadBehavior.hourly,
        powerWatt: 10,
        kwhPerUnit: 0.01,
        maxUnits: 5,
        userRank: 1,
      );

      // Zero & negative budget with non-zero baseline -> baselineDeficit
      final zeroBudget = optimizer.optimize(
        budgetEgp: 0.0,
        currentMeterKwh: 0.0,
        baseline: const HouseholdBaselineModel(),
        appliances: const [sampleAppliance],
        isAutoSmartMode: true,
      );
      expect(zeroBudget.isDeficit, isTrue);
      expect(zeroBudget.totalAllocatedAppliancesKwh, 0.0);

      final negBudget = optimizer.optimize(
        budgetEgp: -100.0,
        currentMeterKwh: 0.0,
        baseline: const HouseholdBaselineModel(),
        appliances: const [sampleAppliance],
        isAutoSmartMode: true,
      );
      expect(negBudget.isDeficit, isTrue);

      // currentMeterKwh already exceeds maxBudgetKwh
      final exceeded = optimizer.optimize(
        budgetEgp: 75.0, // max 100 kWh
        currentMeterKwh: 150.0,
        baseline: const HouseholdBaselineModel(),
        appliances: const [sampleAppliance],
        isAutoSmartMode: true,
      );
      expect(exceeded.remainingKwh, 0.0);
      expect(exceeded.isDeficit, isTrue);

      // Empty appliance list
      final emptyList = optimizer.optimize(
        budgetEgp: 75.0,
        currentMeterKwh: 50.0,
        baseline: zeroBaseline,
        appliances: const [],
        isAutoSmartMode: true,
      );
      expect(emptyList.allocations, isEmpty);
      expect(emptyList.isDeficit, isFalse);
      expect(emptyList.leftoverKwh, closeTo(50.0, 0.05));

      // Duplicate userRank + tiny kwhPerUnit (< 0.025)
      final tinyAndDup = optimizer.optimize(
        budgetEgp: 75.0,
        currentMeterKwh: 99.0, // 1 kWh available
        baseline: zeroBaseline,
        appliances: const [sampleAppliance, dupRank],
        isAutoSmartMode: false,
      );
      expect(tinyAndDup.isDeficit, isFalse);
      expect(
        tinyAndDup.totalAllocatedAppliancesKwh,
        lessThanOrEqualTo(tinyAndDup.availableKwhForAppliances + 1e-6),
      );
    });
  });

  group('BudgetManagementController', () {
    tearDown(() {
      if (Get.isRegistered<BudgetManagementController>()) {
        Get.delete<BudgetManagementController>();
      }
    });

    test('runBudgetOptimization updates optimizationResult, maxAllowedKwh, isOptimizing, and errors', () async {
      final controller = BudgetManagementController(
        repository: _FakeBudgetRepository(),
      );
      Get.put(controller);
      await controller.loadBudget();
      // Wait for auto-optimization triggered by loadBudget() to finish
      while (controller.isOptimizing.value) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }

      expect(controller.maxAllowedKwh.value, greaterThan(0.0));
      expect(controller.isOptimizing.value, isFalse);

      final res = await controller.runBudgetOptimization(
        currentMeterKwh: 50.0,
        baseline: const HouseholdBaselineModel(
          fridgesCount: 0,
          routersCount: 0,
          activeLampsCount: 0,
          phonesCount: 0,
          laptopsCount: 0,
          standbyVampireLoadKwhPerDay: 0.0,
        ),
        appliances: const [
          OptimizerAppliance(
            id: 'ac',
            name: 'AC',
            category: OptimizerApplianceCategory.comfort,
            behavior: OptimizerLoadBehavior.hourly,
            powerWatt: 1500,
            kwhPerUnit: 1.5,
            maxUnits: 10,
          ),
        ],
      );

      expect(res, isNotNull);
      expect(controller.optimizationResult.value, same(res));
      expect(controller.isOptimizing.value, isFalse);
      expect(controller.optimizationError.value, isNull);

      // Error transition
      final failingController = BudgetManagementController(
        repository: _FakeBudgetRepository(),
        optimizerService: const _ThrowingOptimizerService(),
      );
      await failingController.loadBudget();
      while (failingController.isOptimizing.value) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      final failedRes = await failingController.runBudgetOptimization(
        currentMeterKwh: 50.0,
      );
      expect(failedRes, isNull);
      expect(failingController.isOptimizing.value, isFalse);
      expect(failingController.optimizationError.value, contains('Simulated solver failure'));
      failingController.dispose();
    });
  });
}
