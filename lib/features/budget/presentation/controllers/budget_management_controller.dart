import 'dart:async';

import 'package:dartx/dartx.dart';
import 'package:get/get.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/entities/budget_config_entity.dart';
import '../../../../core/database/entities/or_allocation_entity.dart';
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
    BudgetRepository? repository,
    EgyptianTariffSolver? tariffSolver,
    ExactEnergyOptimizerService? optimizerService,
  }) : _repository = repository,
       _tariffSolver = tariffSolver,
       _optimizerService = optimizerService;

  final BudgetRepository? _repository;
  final EgyptianTariffSolver? _tariffSolver;
  final ExactEnergyOptimizerService? _optimizerService;

  @override
  void dependencies() {
    Get.lazyPut<BudgetManagementController>(
      () => BudgetManagementController(
        repository: _repository,
        tariffSolver: _tariffSolver,
        optimizerService: _optimizerService,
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

  BudgetStatus get effectiveStatus =>
      selectedStatus.value ?? monthlyBudget.value!.initialStatus;

  BudgetStatusScenario get selectedScenario {
    if ((hasLiveCycleReadings.value || Get.isRegistered<AppDatabase>()) &&
        monthlyBudget.value != null) {
      final cap = effectiveCap;
      final spent = currentCycleSpendEgp.value;
      final pct = cap > 0 ? ((spent / cap) * 100).round() : 0;
      final remaining = cap - spent;
      final status = cap > 0 && spent > cap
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
    return monthlyBudget.value!.scenarios.firstOrNullWhere(
          (scenario) => scenario.status == effectiveStatus,
        ) ??
        monthlyBudget.value!.scenarios.first;
  }

  BudgetEndOfCycleProjection get liveProjection {
    final opt = optimizationResult.value;
    if (opt != null) {
      final cap = effectiveCap;
      final est = opt.projectedBillEgp;
      final diff = cap - est;
      return BudgetEndOfCycleProjection(
        estimatedCostEgp: est,
        isWithinBudget: diff >= 0,
        estimatedSurplusEgp: diff.abs(),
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
      final diff = cap - est;
      return BudgetEndOfCycleProjection(
        estimatedCostEgp: est,
        isWithinBudget: diff >= 0,
        estimatedSurplusEgp: diff.abs(),
      );
    }
    return monthlyBudget.value!.endOfCycleProjection;
  }

  double get effectiveCap =>
      selectedBudgetCapEgp.value ?? monthlyBudget.value!.initialBudgetCapEgp;

  /// Effective monthly budget passed into the tariff & OR solver after applying [optimizationMode].
  double get targetOptimizationBudgetEgp =>
      effectiveCap * optimizationMode.value.factor;

  double get remainingForScenario =>
      effectiveCap - selectedScenario.metrics.spentEgp;

  int get effectiveCycleDay =>
      selectedBillingCycleStartDay.value ??
      monthlyBudget.value!.settings.billingCycleStartDay;

  Map<BudgetAlertThreshold, bool> get effectiveAlerts =>
      enabledAlerts.value ?? monthlyBudget.value!.settings.enabledAlerts;

  @override
  void onInit() {
    super.onInit();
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
    final cycleReadings =
        readings.where((r) => r.readingDate >= cycleStartMs).toList(growable: false);
    final totalKwh = cycleReadings.sumBy((r) => r.consumptionDifference);
    final nonBaselineDays = cycleReadings
        .where((r) => !r.isBaseline)
        .sumBy((r) => r.daysElapsed > 0 ? r.daysElapsed : 1);
    final elapsedSinceCycleStart =
        now.difference(cycleStart).inDays.clamp(1, 31);
    final effectiveDays = nonBaselineDays > 0 ? nonBaselineDays : elapsedSinceCycleStart;
    currentCycleKwh.value = totalKwh;
    currentCycleSpendEgp.value = _tariffSolver.kwhToCost(totalKwh);
    dailyBurnRateKwh.value = totalKwh / effectiveDays;
  }

  Future<bool> saveBudgetSettings() => _persistBudgetConfig();

  Future<bool> _persistBudgetConfig() async {
    if (!Get.isRegistered<AppDatabase>() || monthlyBudget.value == null) {
      return true;
    }
    final prevCap = selectedBudgetCapEgp.value;
    final prevDay = selectedBillingCycleStartDay.value;
    final prevAlerts = enabledAlerts.value;
    final prevSmart = isAutoSmartMode.value;
    final prevMode = optimizationMode.value;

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
      _activeBudgetConfigId = await db.budgetDao.upsertBudgetConfig(config);
      return true;
    } catch (error) {
      selectedBudgetCapEgp.value = prevCap;
      selectedBillingCycleStartDay.value = prevDay;
      enabledAlerts.value = prevAlerts;
      isAutoSmartMode.value = prevSmart;
      optimizationMode.value = prevMode;
      _recalculateMaxAllowedKwh();
      _triggerAutoOptimize();
      optimizationError.value = error.toString();
      return false;
    }
  }

  void selectStatus(BudgetStatus status) {
    selectedStatus.value = status;
  }

  void updateCap(double value) {
    selectedBudgetCapEgp.value = value;
    _recalculateMaxAllowedKwh();
    _triggerAutoOptimize();
    unawaited(_persistBudgetConfig());
  }

  void updateBillingCycleStartDay(int day) {
    selectedBillingCycleStartDay.value = day;
    unawaited(_persistBudgetConfig());
    if (Get.isRegistered<AppDatabase>()) {
      unawaited(
        _loadCycleConsumption(Get.find<AppDatabase>()).then((_) {
          _triggerAutoOptimize();
        }),
      );
    }
  }

  void updateAlert(BudgetAlertThreshold threshold, bool enabled) {
    enabledAlerts.value = {
      ...effectiveAlerts,
      threshold: enabled,
    };
    unawaited(_persistBudgetConfig());
  }

  void toggleSmartMode(bool enabled) {
    isAutoSmartMode.value = enabled;
    _triggerAutoOptimize();
    unawaited(_persistBudgetConfig());
  }

  void selectOptimizationMode(BudgetOptimizationMode mode) {
    optimizationMode.value = mode;
    _recalculateMaxAllowedKwh();
    _triggerAutoOptimize();
    unawaited(_persistBudgetConfig());
  }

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
    unawaited(
      runBudgetOptimization(
        currentMeterKwh: currentCycleKwh.value,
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
          lower.contains('wi-fi') ||
          lower.contains('wifi') ||
          lower.contains('ثلاجة') ||
          lower.contains('فريزر') ||
          lower.contains('راوتر');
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
      optimizationResult.value = result;
      unawaited(_persistAllocations(result));
      return result;
    } catch (error) {
      optimizationError.value = error.toString();
      return null;
    } finally {
      isOptimizing.value = false;
    }
  }

  Future<void> _persistAllocations(BudgetOptimizationResult result) async {
    final configId = _activeBudgetConfigId;
    if (!Get.isRegistered<AppDatabase>() || configId == null) return;
    final db = Get.find<AppDatabase>();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final rows = <OrAllocationEntity>[];
    for (final alloc in result.allocations) {
      final applianceId = int.tryParse(alloc.appliance.id);
      if (applianceId == null) continue;
      rows.add(
        OrAllocationEntity(
          meterId: _activeMeterId,
          budgetConfigId: configId,
          applianceId: applianceId,
          allocatedUnits: alloc.allocatedUnits,
          allocatedKwh: alloc.allocatedKwh,
          estimatedCostEgp: _tariffSolver.kwhToCost(alloc.allocatedKwh),
          computedAt: nowMs,
        ),
      );
    }
    await db.budgetDao.clearAllocationsByMeter(_activeMeterId);
    await db.budgetDao.clearAllocations(configId);
    if (rows.isNotEmpty) {
      await db.budgetDao.insertAllocations(rows);
    }
  }
}
