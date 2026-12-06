import 'dart:async';

import 'package:dartx/dartx.dart';
import 'package:get/get.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/entities/or_allocation_entity.dart';
import '../../../analytics/presentation/controllers/analytics_controller.dart';
import '../../../budget/presentation/controllers/budget_management_controller.dart';
import '../../../budget/services/egyptian_tariff_solver.dart';
import '../../data/datasources/appliance_demo_data_source.dart';
import '../../data/repositories/demo_appliance_repository.dart';
import '../../data/repositories/floor_appliance_repository.dart';
import '../../domain/entities/appliance.dart';
import '../../domain/entities/appliance_dashboard_data.dart';
import '../../domain/entities/appliance_form_draft.dart';
import '../../domain/entities/appliance_management_summary.dart';
import '../../domain/repositories/appliance_repository.dart';

/// Binding that lazily registers [AppliancesController].
class AppliancesBinding extends Bindings {
  AppliancesBinding({ApplianceRepository? repository}) : _repository = repository;

  final ApplianceRepository? _repository;

  @override
  void dependencies() {
    Get.lazyPut<AppliancesController>(
      () => AppliancesController(repository: _repository),
    );
  }
}

/// Manages loading state and dashboard data for [AppliancesManagementScreen].
class AppliancesController extends GetxController {
  AppliancesController({ApplianceRepository? repository})
    : _repository =
          repository ??
          (Get.isRegistered<AppDatabase>()
              ? FloorApplianceRepository(Get.find<AppDatabase>())
              : DemoApplianceRepository(
                  dataSource: const ApplianceDemoDataSource(),
                ));

  final ApplianceRepository _repository;
  StreamSubscription<ApplianceDashboardData>? _dashboardSubscription;
  StreamSubscription<List<OrAllocationEntity>>? _allocationsSubscription;

  final isLoading = true.obs;
  final hasError = false.obs;
  final dashboardData = Rxn<ApplianceDashboardData>();
  final suggestedDailyHoursByApplianceId = <String, double>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _subscribeOrLoad();
  }

  Future<void> refreshForActiveMeter() async {
    await _dashboardSubscription?.cancel();
    _dashboardSubscription = null;
    await _allocationsSubscription?.cancel();
    _allocationsSubscription = null;
    suggestedDailyHoursByApplianceId.clear();
    _subscribeOrLoad();
  }

  void _subscribeOrLoad() {
    final repo = _repository;
    if (repo is FloorApplianceRepository) {
      isLoading.value = true;
      _dashboardSubscription = repo.watchDashboardData().listen(
        (data) {
          dashboardData.value = data;
          hasError.value = false;
          isLoading.value = false;
        },
        onError: (_) {
          hasError.value = true;
          isLoading.value = false;
        },
      );
      unawaited(_watchOrAllocations());
    } else {
      loadDashboardData();
    }
  }

  Future<void> _watchOrAllocations() async {
    if (!Get.isRegistered<AppDatabase>()) return;
    final db = Get.find<AppDatabase>();
    final meter = await db.meterDao.getActiveMeter();
    final config = await db.budgetDao.getBudgetForMeter(meter?.id ?? 1);
    final configId = config?.id;
    if (configId == null || isClosed) return;
    _allocationsSubscription = db.budgetDao.watchAllocations(configId).listen((
      rows,
    ) {
      final mapped = <String, double>{};
      for (final row in rows) {
        mapped['${row.applianceId}'] = row.allocatedUnits / 30.0;
      }
      suggestedDailyHoursByApplianceId.assignAll(mapped);
    });
  }

  @override
  void onClose() {
    _dashboardSubscription?.cancel();
    _allocationsSubscription?.cancel();
    super.onClose();
  }

  Future<bool> saveDraft(ApplianceFormDraft draft) async {
    final previous = dashboardData.value;
    final kwh =
        (draft.powerWatts * draft.quantity / 1000.0) *
        draft.operatingHoursPerDay *
        draft.operatingDaysPerMonth;
    final cost = EgyptianTariffSolver.defaultEgyptianResidential
        .consumptionCostForKwh(kwh);
    final optimisticId =
        draft.id ?? 'temp-${DateTime.now().millisecondsSinceEpoch}';
    final optimisticAppliance = Appliance(
      id: optimisticId,
      name: draft.name,
      category: draft.category,
      ratedPowerWatts: draft.powerWatts,
      ratedVoltageVolts: draft.voltage,
      quantity: draft.quantity,
      isLed: draft.isLed,
      operatingHoursPerDay: draft.operatingHoursPerDay,
      operatingDaysPerMonth: draft.operatingDaysPerMonth,
      monthlyConsumptionKwh: kwh,
      monthlyEstimatedCostEgp: cost,
    );

    final currentList = List<Appliance>.from(previous?.appliances ?? const []);
    final existingIdx =
        draft.id != null ? currentList.indexWhere((a) => a.id == draft.id) : -1;
    if (existingIdx >= 0) {
      currentList[existingIdx] = optimisticAppliance;
    } else {
      currentList.add(optimisticAppliance);
    }
    dashboardData.value = _recomputeDashboard(currentList);

    try {
      final repo = _repository;
      if (repo is FloorApplianceRepository) {
        await repo.saveDraft(draft);
      } else {
        await loadDashboardData();
      }
      _notifyDependentControllers();
      return true;
    } catch (_) {
      dashboardData.value = previous;
      return false;
    }
  }

  Future<bool> deleteAppliance(String id) async {
    final previous = dashboardData.value;
    if (previous != null) {
      final updatedList =
          previous.appliances.where((a) => a.id != id).toList(growable: false);
      dashboardData.value = _recomputeDashboard(updatedList);
    }
    try {
      final repo = _repository;
      if (repo is FloorApplianceRepository) {
        await repo.deleteById(id);
      }
      _notifyDependentControllers();
      return true;
    } catch (_) {
      dashboardData.value = previous;
      return false;
    }
  }

  void _notifyDependentControllers() {
    if (Get.isRegistered<AnalyticsController>()) {
      unawaited(Get.find<AnalyticsController>().loadDashboardData());
    }
    if (Get.isRegistered<BudgetManagementController>()) {
      unawaited(Get.find<BudgetManagementController>().loadBudget());
    }
  }

  ApplianceDashboardData _recomputeDashboard(List<Appliance> appliances) {
    final totalKwh = appliances.sumBy((a) => a.monthlyConsumptionKwh);
    final totalCost =
        EgyptianTariffSolver.defaultEgyptianResidential.kwhToCost(totalKwh);
    final largest = appliances.maxBy((a) => a.monthlyConsumptionKwh);
    final share = (totalKwh > 0 && largest != null)
        ? ((largest.monthlyConsumptionKwh / totalKwh) * 100).round()
        : 0;
    final tier =
        EgyptianTariffSolver.defaultEgyptianResidential.tierIndexForKwh(
          totalKwh,
        ) +
        1;
    return ApplianceDashboardData(
      summary: ApplianceManagementSummary(
        activeApplianceCount: appliances.length,
        efficiencyPercent: appliances.isEmpty ? 100 : 85,
        totalMonthlyConsumptionKwh: totalKwh,
        estimatedMonthlyCostEgp: totalCost,
        tariffTierNumber: tier,
        largestConsumerApplianceId: largest?.id ?? '',
        largestConsumerSharePercent: share,
      ),
      appliances: appliances,
    );
  }

  Future<void> loadDashboardData() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      dashboardData.value = await _repository.getDashboardData();
    } catch (_) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }
}
