import 'dart:async';

import 'package:dartx/dartx.dart';
import 'package:get/get.dart';

import '../../../../core/database/active_meter_controller.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/entities/budget_config_entity.dart';
import '../../../../core/database/entities/or_allocation_entity.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../appliances/domain/entities/appliance.dart';
import '../../../appliances/domain/entities/appliance_category.dart';
import '../../../appliances/presentation/controllers/appliances_controller.dart';
import '../../data/datasources/budget_demo_data_source.dart';
import '../../data/repositories/demo_budget_repository.dart';
import '../../domain/entities/budget_end_of_cycle_projection.dart';
import '../../domain/entities/budget_settings.dart';
import '../../domain/entities/budget_spending_metrics.dart';
import '../../domain/entities/budget_status_scenario.dart';
import '../../domain/entities/monthly_budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../services/egyptian_tariff_solver.dart';
import '../../services/exact_energy_optimizer_service.dart';

/// Controls target budget utilization for the OR appliance schedule solver.
enum BudgetOptimizationMode {
  eco(0.80),
  balanced(0.95),
  full(1.00);

  const BudgetOptimizationMode(this.factor);

  /// Fraction of [BudgetManagementController.effectiveCap] allocated by OR.
  final double factor;
}

/// Binding that lazily registers [BudgetManagementController].
class BudgetManagementBinding extends Bindings {
  BudgetManagementBinding({
    this.repository,
    this.tariffSolver,
    this.optimizerService,
  });

  final BudgetRepository? repository;
  final EgyptianTariffSolver? tariffSolver;
  final ExactEnergyOptimizerService? optimizerService;

  @override
  void dependencies() {
    Get.lazyPut<BudgetManagementController>(
      () => BudgetManagementController(
        repository: repository,
        tariffSolver: tariffSolver,
        optimizerService: optimizerService,
      ),
    );
  }
}

/// Manages monthly budget loading, scenario selection, tariff inversion,
/// exact OR optimization, and settings state.
class BudgetManagementController extends GetxController {
  BudgetManagementController({
    BudgetRepository? repository,
    EgyptianTariffSolver? tariffSolver,
    ExactEnergyOptimizerService? optimizerService,
  }) : _repository =
           repository ??
           DemoBudgetRepository(dataSource: const BudgetDemoDataSource()),
       _tariffSolver =
           tariffSolver ?? EgyptianTariffSolver.defaultEgyptianResidential,
       _optimizerService =
           optimizerService ??
           ExactEnergyOptimizerService(
             tariffConfig:
                 tariffSolver ?? EgyptianTariffSolver.defaultEgyptianResidential,
           );

  final BudgetRepository _repository;
  final EgyptianTariffSolver _tariffSolver;
  final ExactEnergyOptimizerService _optimizerService;
  int _activeMeterId = 1;
  int? _activeBudgetConfigId;

  final isLoading = true.obs;
  final hasError = false.obs;
  final errorMessage = RxnString();
  final monthlyBudget = Rxn<MonthlyBudget>();

  final isOptimizing = false.obs;
  final optimizationError = RxnString();
  final optimizationResult = Rxn<BudgetOptimizationResult>();
  final maxAllowedKwh = 0.0.obs;
  final fixedServiceFeeEgp = 0.0.obs;
  final variableBudgetEgp = 0.0.obs;
  final isAutoSmartMode = true.obs;
  final optimizationMode = BudgetOptimizationMode.full.obs;
  final currentCycleKwh = 0.0.obs;
  final currentCycleSpendEgp = 0.0.obs;
  final dailyBurnRateKwh = 0.0.obs;
  final hasLiveCycleReadings = false.obs;

  final selectedStatus = Rxn<BudgetStatus>();
  final selectedBudgetCapEgp = RxnDouble();
  final selectedBillingCycleStartDay = RxnInt();
  final enabledAlerts = Rxn<Map<BudgetAlertThreshold, bool>>();

  AppliancesController? _appliancesController;
  Worker? _appliancesWorker;
  Worker? _meterWorker;
  int _optimizationGeneration = 0;

  BudgetStatus get effectiveStatus =>
      selectedStatus.value ??
      monthlyBudget.value?.initialStatus ??
      BudgetStatus.normal;

  BudgetStatusScenario get selectedScenario {
    final loaded = monthlyBudget.value;
    if ((hasLiveCycleReadings.value || Get.isRegistered<AppDatabase>()) &&
        loaded != null) {
      final cap = effectiveCap;
      final spent = currentCycleSpendEgp.value;
      final pct = cap > 0
          ? ((spent / cap) * 100).round().clamp(0, 9999)
          : (spent > 0 ? 100 : 0);
      final remaining = cap - spent;
      final status = (cap > 0 && spent > cap)
          ? BudgetStatus.critical
          : (cap > 0 && pct >= 80 ? BudgetStatus.warning : BudgetStatus.normal);
      return BudgetStatusScenario(
        status: status,
        metrics: BudgetSpendingMetrics(
          budgetCapEgp: cap,
          warningThresholdEgp: cap * 0.8,
          spentEgp: spent,
          percentageConsumed: pct,
          remainingBudgetEgp: remaining >= 0 ? remaining : null,
          amountOverBudgetEgp: remaining < 0 ? -remaining : null,
        ),
      );
    }
    if (loaded == null) {
      return const BudgetStatusScenario(
        status: BudgetStatus.normal,
        metrics: BudgetSpendingMetrics(
          budgetCapEgp: 0,
          warningThresholdEgp: 0,
          spentEgp: 0,
          percentageConsumed: 0,
          remainingBudgetEgp: 0,
        ),
      );
    }
    return loaded.scenarios.firstOrNullWhere(
          (scenario) => scenario.status == effectiveStatus,
        ) ??
        loaded.scenarios.first;
  }

  BudgetEndOfCycleProjection get liveProjection {
    final appliancesEmpty =
        (_appliancesController?.dashboardData.value?.appliances ?? const [])
            .isEmpty;
    if (Get.isRegistered<AppDatabase>() &&
        appliancesEmpty &&
        (!hasLiveCycleReadings.value || currentCycleKwh.value <= 0)) {
      final cap = effectiveCap;
      return BudgetEndOfCycleProjection(
        estimatedCostEgp: 0.0,
        isWithinBudget: true,
        estimatedSurplusEgp: cap > 0 ? cap : 0.0,
      );
    }
    final opt = optimizationResult.value;
    if (opt != null) {
      final cap = effectiveCap;
      final est = opt.projectedBillEgp;
      final isWithin = cap <= 0 || est <= cap;
      return BudgetEndOfCycleProjection(
        estimatedCostEgp: est,
        isWithinBudget: isWithin,
        estimatedSurplusEgp: cap > 0 ? (cap - est).abs() : 0.0,
      );
    }
    if (hasLiveCycleReadings.value || Get.isRegistered<AppDatabase>()) {
      final cap = effectiveCap;
      final now = DateTime.now();
      final cycleDay = effectiveCycleDay.clamp(1, 28);
      final nextCycleStart = now.day >= cycleDay
          ? DateTime(now.year, now.month + 1, cycleDay)
          : DateTime(now.year, now.month, cycleDay);
      final remainingDays = nextCycleStart.difference(now).inDays.clamp(0, 31);
      final projectedKwh =
          currentCycleKwh.value + (dailyBurnRateKwh.value * remainingDays);
      final est = dailyBurnRateKwh.value > 0
          ? _tariffSolver.kwhToCost(projectedKwh)
          : currentCycleSpendEgp.value;
      final isWithin = cap <= 0 || est <= cap;
      return BudgetEndOfCycleProjection(
        estimatedCostEgp: est,
        isWithinBudget: isWithin,
        estimatedSurplusEgp: cap > 0 ? (cap - est).abs() : 0.0,
      );
    }
    return monthlyBudget.value?.endOfCycleProjection ??
        const BudgetEndOfCycleProjection(
          estimatedCostEgp: 0,
          isWithinBudget: true,
          estimatedSurplusEgp: 0,
        );
  }

  double get effectiveCap =>
      selectedBudgetCapEgp.value ??
      monthlyBudget.value?.initialBudgetCapEgp ??
      0.0;

  /// Effective monthly budget passed into the tariff & OR solver after applying [optimizationMode].
  double get targetOptimizationBudgetEgp =>
      effectiveCap * optimizationMode.value.factor;

  double get remainingForScenario =>
      effectiveCap - selectedScenario.metrics.spentEgp;

  int get effectiveCycleDay =>
      (selectedBillingCycleStartDay.value ??
              monthlyBudget.value?.settings.billingCycleStartDay ??
              1)
          .clamp(1, 28);

  Map<BudgetAlertThreshold, bool> get effectiveAlerts =>
      enabledAlerts.value ??
      monthlyBudget.value?.settings.enabledAlerts ??
      const {
        BudgetAlertThreshold.preventive80: true,
        BudgetAlertThreshold.breach100: true,
      };

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<ActiveMeterController>()) {
      _meterWorker = ever(
        Get.find<ActiveMeterController>().activeMeter,
        (_) => unawaited(loadBudget()),
      );
    }
    loadBudget();
  }

  Future<void> loadBudget() async {
    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = null;
    try {
      final loaded = await _repository.getMonthlyBudget();
      if (Get.isRegistered<AppDatabase>()) {
        final db = Get.find<AppDatabase>();
        final meter = await db.meterDao.getActiveMeter();
        _activeMeterId = meter?.id ?? 1;
        final config = await db.budgetDao.getBudgetForMeter(_activeMeterId);
        if (config != null) {
          _activeBudgetConfigId = config.id;
          selectedBudgetCapEgp.value = config.monthlyCapEgp;
          selectedBillingCycleStartDay.value = config.billingCycleStartDay;
          isAutoSmartMode.value = config.isAutoSmartMode;
          optimizationMode.value = BudgetOptimizationMode.values.firstWhere(
            (m) => m.name == config.optimizationMode,
            orElse: () => BudgetOptimizationMode.balanced,
          );
          enabledAlerts.value = {
            BudgetAlertThreshold.preventive80: config.preventiveAlert80,
            BudgetAlertThreshold.breach100: config.breachAlert100,
          };
        } else {
          _activeBudgetConfigId = null;
          selectedBudgetCapEgp.value = 0.0;
          selectedBillingCycleStartDay.value = 1;
          isAutoSmartMode.value = true;
          optimizationMode.value = BudgetOptimizationMode.balanced;
          enabledAlerts.value = const {
            BudgetAlertThreshold.preventive80: true,
            BudgetAlertThreshold.breach100: true,
          };
        }
      }
      monthlyBudget.value = loaded;
      if (Get.isRegistered<AppDatabase>()) {
        await _loadCycleConsumption(Get.find<AppDatabase>());
      }
      _recalculateMaxAllowedKwh();
      _triggerAutoOptimize();
    } catch (error) {
      hasError.value = true;
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadCycleConsumption(AppDatabase db) async {
    final readings = await db.readingDao.getReadingsByMeter(_activeMeterId);
    hasLiveCycleReadings.value = readings.isNotEmpty;
    if (readings.isEmpty) {
      currentCycleKwh.value = 0.0;
      currentCycleSpendEgp.value = 0.0;
      dailyBurnRateKwh.value = 0.0;
      return;
    }
    final now = DateTime.now();
    final cycleDay = effectiveCycleDay.clamp(1, 28);
    final cycleStart = now.day >= cycleDay
        ? DateTime(now.year, now.month, cycleDay)
        : DateTime(now.year, now.month - 1, cycleDay);
    final cycleStartMs = cycleStart.millisecondsSinceEpoch;
    final cycleReadings = readings
        .where((r) => !r.isBaseline && r.readingDate >= cycleStartMs)
        .toList(growable: false);
    final totalKwh = cycleReadings.sumBy(
      (r) => r.consumptionDifference > 0 ? r.consumptionDifference : 0.0,
    );
    final elapsedSinceCycleStart =
        (now.difference(cycleStart).inDays + 1).clamp(1, 31);
    currentCycleKwh.value = totalKwh;
    currentCycleSpendEgp.value = _tariffSolver.kwhToCost(totalKwh);
    dailyBurnRateKwh.value = totalKwh / elapsedSinceCycleStart;

    final cap = effectiveCap;
    if (cap > 0 && currentCycleSpendEgp.value > 0) {
      final ratio = currentCycleSpendEgp.value / cap;
      if (ratio >= 1.0 &&
          (effectiveAlerts[BudgetAlertThreshold.breach100] ?? true)) {
        unawaited(
          NotificationService.triggerBudgetThresholdAlert(
            meterId: _activeMeterId,
            percent: 100,
            currentSpendEgp: currentCycleSpendEgp.value,
            capEgp: cap,
          ),
        );
      } else if (ratio >= 0.8 &&
          (effectiveAlerts[BudgetAlertThreshold.preventive80] ?? true)) {
        unawaited(
          NotificationService.triggerBudgetThresholdAlert(
            meterId: _activeMeterId,
            percent: 80,
            currentSpendEgp: currentCycleSpendEgp.value,
            capEgp: cap,
          ),
        );
      }
    }
  }

  ({
    double? cap,
    int? day,
    Map<BudgetAlertThreshold, bool>? alerts,
    bool smart,
    BudgetOptimizationMode mode,
  }) _captureSnapshot() => (
    cap: selectedBudgetCapEgp.value,
    day: selectedBillingCycleStartDay.value,
    alerts: enabledAlerts.value == null
        ? null
        : Map<BudgetAlertThreshold, bool>.of(enabledAlerts.value!),
    smart: isAutoSmartMode.value,
    mode: optimizationMode.value,
  );

  Future<bool> saveBudgetSettings() => _persistBudgetConfig();

  Future<bool> _persistBudgetConfig({
    ({
      double? cap,
      int? day,
      Map<BudgetAlertThreshold, bool>? alerts,
      bool smart,
      BudgetOptimizationMode mode,
    })? rollbackSnapshot,
  }) async {
    if (!Get.isRegistered<AppDatabase>() || monthlyBudget.value == null) {
      return true;
    }
    final prev = rollbackSnapshot ?? _captureSnapshot();

    try {
      final db = Get.find<AppDatabase>();
      final alerts = effectiveAlerts;
      final config = BudgetConfigEntity(
        id: _activeBudgetConfigId,
        meterId: _activeMeterId,
        monthlyCapEgp: effectiveCap,
        billingCycleStartDay: effectiveCycleDay,
        optimizationMode: optimizationMode.value.name,
        isAutoSmartMode: isAutoSmartMode.value,
        preventiveAlert80: alerts[BudgetAlertThreshold.preventive80] ?? true,
        breachAlert100: alerts[BudgetAlertThreshold.breach100] ?? true,
      );
      _activeBudgetConfigId = await db.safeSaveBudgetConfig(config);
      return true;
    } catch (error) {
      if (!isClosed) {
        selectedBudgetCapEgp.value = prev.cap;
        selectedBillingCycleStartDay.value = prev.day;
        enabledAlerts.value = prev.alerts;
        isAutoSmartMode.value = prev.smart;
        optimizationMode.value = prev.mode;
        _recalculateMaxAllowedKwh();
        _triggerAutoOptimize();
        optimizationError.value = error.toString();
      }
      return false;
    }
  }

  void selectStatus(BudgetStatus status) {
    selectedStatus.value = status;
  }

  void updateCap(double value) {
    final prev = _captureSnapshot();
    selectedBudgetCapEgp.value = value.isFinite && value >= 0 ? value : 0.0;
    _recalculateMaxAllowedKwh();
    _triggerAutoOptimize();
    unawaited(_persistBudgetConfig(rollbackSnapshot: prev));
  }

  void updateBillingCycleStartDay(int day) {
    final prev = _captureSnapshot();
    selectedBillingCycleStartDay.value = day.clamp(1, 28);
    unawaited(_persistBudgetConfig(rollbackSnapshot: prev));
    if (Get.isRegistered<AppDatabase>()) {
      unawaited(
        _loadCycleConsumption(Get.find<AppDatabase>()).then((_) {
          if (!isClosed) _triggerAutoOptimize();
        }),
      );
    }
  }

  void updateAlert(BudgetAlertThreshold threshold, bool enabled) {
    final prev = _captureSnapshot();
    enabledAlerts.value = {
      ...effectiveAlerts,
      threshold: enabled,
    };
    unawaited(_persistBudgetConfig(rollbackSnapshot: prev));
  }

  void toggleSmartMode(bool enabled) {
    final prev = _captureSnapshot();
    isAutoSmartMode.value = enabled;
    _triggerAutoOptimize();
    unawaited(_persistBudgetConfig(rollbackSnapshot: prev));
  }

  void selectOptimizationMode(BudgetOptimizationMode mode) {
    final prev = _captureSnapshot();
    optimizationMode.value = mode;
    _recalculateMaxAllowedKwh();
    _triggerAutoOptimize();
    unawaited(_persistBudgetConfig(rollbackSnapshot: prev));
  }

  bool isBoundToAppliances(AppliancesController appliancesController) =>
      identical(_appliancesController, appliancesController);

  /// Attaches [AppliancesController] and re-runs OR optimization whenever appliances change.
  void bindAppliances(AppliancesController appliancesController) {
    if (identical(_appliancesController, appliancesController)) return;
    _appliancesController = appliancesController;
    _appliancesWorker?.dispose();
    _appliancesWorker = ever(
      appliancesController.dashboardData,
      (_) => _triggerAutoOptimize(),
    );
    _triggerAutoOptimize();
  }

  void _triggerAutoOptimize() {
    if (monthlyBudget.value == null) return;
    final appliances =
        _appliancesController?.dashboardData.value?.appliances ?? const [];
    final mapped = mapAppliances(appliances);
    const baseline = HouseholdBaselineModel.zero();
    unawaited(
      runBudgetOptimization(
        currentMeterKwh: currentCycleKwh.value,
        baseline: baseline,
        appliances: mapped,
      ),
    );
  }

  /// Maps domain [Appliance] profiles into [OptimizerAppliance] inputs.
  List<OptimizerAppliance> mapAppliances(List<Appliance> appliances) {
    return appliances.mapIndexed((index, a) {
      final category = switch (a.category) {
        ApplianceCategory.refrigeration ||
        ApplianceCategory.lighting ||
        ApplianceCategory.waterPumps ||
        ApplianceCategory.cooking => OptimizerApplianceCategory.essential,
        ApplianceCategory.cooling ||
        ApplianceCategory.heating ||
        ApplianceCategory.other => OptimizerApplianceCategory.comfort,
        ApplianceCategory.entertainment => OptimizerApplianceCategory.leisure,
      };
      final kwhPerHour = (a.ratedPowerWatts * a.quantity) / 1000.0;
      final days = (a.operatingDaysPerMonth ?? 30).clamp(1, 31);
      final lower = a.name.toLowerCase();
      final isEssential24x7 =
          (a.operatingHoursPerDay ?? 0.0) >= 23.0 ||
          a.category == ApplianceCategory.refrigeration ||
          lower.contains('refrigerator') ||
          lower.contains('freezer') ||
          lower.contains('router') ||
          lower.contains('modem') ||
          lower.contains('ثلاجة') ||
          lower.contains('فريزر') ||
          lower.contains('راوتر') ||
          lower.contains('مودم');
      final maxHoursPerMonth = isEssential24x7
          ? (24 * days).clamp(1, 744)
          : ((a.operatingHoursPerDay ?? 4.0) * days).round().clamp(1, 744);
      return OptimizerAppliance(
        id: a.id,
        name: a.name,
        category: category,
        behavior: OptimizerLoadBehavior.hourly,
        powerWatt: a.ratedPowerWatts,
        kwhPerUnit: kwhPerHour,
        minUnits: isEssential24x7 ? maxHoursPerMonth : 0,
        maxUnits: maxHoursPerMonth,
        userRank: index + 1,
        isEssential24x7: isEssential24x7,
      );
    }).toList(growable: false);
  }

  @override
  void onClose() {
    _appliancesWorker?.dispose();
    _meterWorker?.dispose();
    super.onClose();
  }

  double calculateBillForKwh(double kwh) => _tariffSolver.kwhToCost(kwh);

  void _recalculateMaxAllowedKwh() {
    if (monthlyBudget.value == null) return;
    final breakdown = _tariffSolver.decomposeBudget(targetOptimizationBudgetEgp);
    maxAllowedKwh.value = breakdown.maxAllowedKwh;
    fixedServiceFeeEgp.value = breakdown.fixedServiceFeeEgp;
    variableBudgetEgp.value = breakdown.variableBudgetEgp;
  }

  /// Runs the 4-layer Bounded Knapsack DP solver asynchronously without blocking the UI thread.
  Future<BudgetOptimizationResult?> runBudgetOptimization({
    required double currentMeterKwh,
    HouseholdBaselineModel baseline = const HouseholdBaselineModel(),
    List<OptimizerAppliance> appliances = const [],
  }) async {
    final gen = ++_optimizationGeneration;
    isOptimizing.value = true;
    optimizationError.value = null;
    try {
      final result = await _optimizerService.optimizeAsync(
        budgetEgp: targetOptimizationBudgetEgp,
        currentMeterKwh: currentMeterKwh,
        baseline: baseline,
        appliances: appliances,
        isAutoSmartMode: isAutoSmartMode.value,
      );
      if (isClosed || gen != _optimizationGeneration) return null;
      optimizationResult.value = result;
      unawaited(_persistAllocations(result, gen));
      return result;
    } catch (error) {
      if (!isClosed && gen == _optimizationGeneration) {
        optimizationError.value = error.toString();
      }
      return null;
    } finally {
      if (!isClosed && gen == _optimizationGeneration) {
        isOptimizing.value = false;
      }
    }
  }

  Future<void> _persistAllocations(
    BudgetOptimizationResult result,
    int gen,
  ) async {
    final configId = _activeBudgetConfigId;
    if (!Get.isRegistered<AppDatabase>() || configId == null) return;
    try {
      final db = Get.find<AppDatabase>();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final totalAppKwh = result.totalAllocatedAppliancesKwh;
      final totalProjectedKwh = result.totalProjectedKwh;
      final totalVarCost = result.variableBillEgp;
      final effectiveAvgRate =
          totalProjectedKwh > 0 ? (totalVarCost / totalProjectedKwh) : 0.0;

      final rows = <OrAllocationEntity>[];
      for (final alloc in result.allocations) {
        final applianceId = int.tryParse(alloc.appliance.id);
        if (applianceId == null) continue;
        final proportionalCost = totalAppKwh > 0
            ? alloc.allocatedKwh * effectiveAvgRate
            : 0.0;
        rows.add(
          OrAllocationEntity(
            meterId: _activeMeterId,
            budgetConfigId: configId,
            applianceId: applianceId,
            allocatedUnits: alloc.allocatedUnits,
            allocatedKwh: alloc.allocatedKwh,
            estimatedCostEgp: proportionalCost,
            computedAt: nowMs,
          ),
        );
      }
      if (isClosed || gen != _optimizationGeneration) return;
      await db.replaceAllocationsAtomically(
        meterId: _activeMeterId,
        configId: configId,
        rows: rows,
      );
    } catch (error, stackTrace) {
      appLogger.error(
        'Failed to persist OR appliance allocations',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
