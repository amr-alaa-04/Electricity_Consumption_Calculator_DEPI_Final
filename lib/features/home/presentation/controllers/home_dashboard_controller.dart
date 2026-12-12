import 'dart:async';

import 'package:dartx/dartx.dart';
import 'package:get/get.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/entities/appliance_entity.dart';
import '../../../../core/database/entities/budget_config_entity.dart';
import '../../../../core/database/entities/meter_entity.dart';
import '../../../../core/database/entities/reading_record_entity.dart';
import '../../../budget/services/egyptian_tariff_solver.dart';

/// Daily bar-chart point shown on [HomeConsumptionTrendCard].
class HomeTrendPoint {
  const HomeTrendPoint({required this.value, required this.barHeight});

  final String value;
  final double barHeight;
}

/// Top appliance summary shown on [HomeAppliancesCard].
class HomeTopApplianceItem {
  const HomeTopApplianceItem({
    required this.name,
    required this.category,
    required this.hoursPerDay,
    required this.sharePercent,
    required this.energyKwh,
  });

  final String name;
  final String category;
  final double hoursPerDay;
  final String sharePercent;
  final String energyKwh;
}

/// Reactive controller backing [MainHomeScreen] cards from local Floor SQLite.
class HomeDashboardController extends GetxController {
  StreamSubscription<MeterEntity?>? _activeMeterSub;
  StreamSubscription<List<ReadingRecordEntity>>? _readingsSub;
  StreamSubscription<List<ApplianceEntity>>? _appliancesSub;
  StreamSubscription<BudgetConfigEntity?>? _budgetSub;
  int? _subscribedMeterId;

  final latestMeterReading = '0'.obs;
  final currentConsumptionKwh = '0'.obs;
  final estimatedBillEgp = '0.00'.obs;
  final tierStartKwh = '0'.obs;
  final tierEndKwh = '50'.obs;
  final previousMonthChange = '0%'.obs;
  final billingDaysRemaining = '30'.obs;

  final budgetProgress = 0.0.obs;
  final budgetSpentEgp = '0.00'.obs;
  final budgetPercent = '0%'.obs;
  final budgetLimitEgp = '0'.obs;
  final budgetRemainingEgp = '0.00'.obs;
  final showBudgetWarning = false.obs;

  final trendPoints = <HomeTrendPoint>[].obs;
  final topAppliances = <HomeTopApplianceItem>[].obs;

  double _latestCycleCost = 0.0;
  double _monthlyCap = 0.0;
  int _billingCycleStartDay = 1;
  bool _isDigitalPrepaid = false;

  @override
  void onInit() {
    super.onInit();
    _recomputeRemainingDays();
    if (!Get.isRegistered<AppDatabase>()) return;
    final db = Get.find<AppDatabase>();
    _activeMeterSub = db.meterDao.watchActiveMeter().listen(
      (meter) {
        if (isClosed) return;
        _isDigitalPrepaid =
            (meter?.meterType.toLowerCase() ?? 'mechanical') == 'digital';
        final meterId = meter?.id;
        if (meterId == null) {
          _subscribedMeterId = null;
          _resetDashboard();
          return;
        }
        if (_subscribedMeterId == meterId) return;
        _subscribedMeterId = meterId;
        _subscribeForMeter(db, meterId);
      },
      onError: (_) {},
    );
  }

  void _resetDashboard() {
    _readingsSub?.cancel();
    _appliancesSub?.cancel();
    _budgetSub?.cancel();
    latestMeterReading.value = '0';
    currentConsumptionKwh.value = '0';
    estimatedBillEgp.value = '0.00';
    tierStartKwh.value = '0';
    tierEndKwh.value = '50';
    previousMonthChange.value = '0%';
    trendPoints.clear();
    topAppliances.clear();
    _latestCycleCost = 0.0;
    _monthlyCap = 0.0;
    _updateBudgetMetrics();
  }

  void _subscribeForMeter(AppDatabase db, int meterId) {
    _readingsSub?.cancel();
    _appliancesSub?.cancel();
    _budgetSub?.cancel();
    _readingsSub = db.readingDao
        .watchReadingsByMeter(meterId)
        .listen(_onReadingsUpdated, onError: (_) {});
    _appliancesSub = db.applianceDao
        .watchAppliancesByMeter(meterId)
        .listen(_onAppliancesUpdated, onError: (_) {});
    _budgetSub = db.budgetDao.watchBudgetForMeter(meterId).listen(
      (cfg) {
        if (isClosed) return;
        _monthlyCap = cfg?.monthlyCapEgp ?? 0.0;
        _billingCycleStartDay = (cfg?.billingCycleStartDay ?? 1).clamp(1, 28);
        _recomputeRemainingDays();
        _updateBudgetMetrics();
      },
      onError: (_) {},
    );
  }

  void _onReadingsUpdated(List<ReadingRecordEntity> readings) {
    if (isClosed || _isDigitalPrepaid) return;
    if (readings.isEmpty) {
      latestMeterReading.value = '0';
      currentConsumptionKwh.value = '0';
      estimatedBillEgp.value = '0.00';
      tierStartKwh.value = '0';
      tierEndKwh.value = '50';
      previousMonthChange.value = '0%';
      trendPoints.clear();
      _latestCycleCost = 0.0;
      _updateBudgetMetrics();
      return;
    }

    final latest = readings.first;
    latestMeterReading.value = latest.currentReading.toStringAsFixed(0);
    final safeDiff = latest.consumptionDifference > 0
        ? latest.consumptionDifference
        : 0.0;
    currentConsumptionKwh.value = safeDiff.toStringAsFixed(0);
    final safeBill =
        latest.estimatedBillCostEgp > 0 ? latest.estimatedBillCostEgp : 0.0;
    estimatedBillEgp.value = safeBill.toStringAsFixed(2);
    _latestCycleCost = safeBill;

    final bracketIndex = EgyptianTariffSolver.defaultEgyptianResidential
        .tierIndexForKwh(safeDiff);
    final bracket = EgyptianTariffSolver.defaultTiers[bracketIndex];
    tierStartKwh.value = bracket.fromKwh.toInt().toString();
    tierEndKwh.value =
        bracket.toKwh.isInfinite ? '1000+' : bracket.toKwh.toInt().toString();

    if (readings.length > 1 && readings[1].consumptionDifference > 0) {
      final prev = readings[1].consumptionDifference;
      final deltaPct = ((safeDiff - prev) / prev) * 100.0;
      final sign = deltaPct >= 0 ? '+' : '';
      previousMonthChange.value = '$sign${deltaPct.toStringAsFixed(1)}%';
    } else {
      previousMonthChange.value = '0%';
    }

    final dailyAvg = (safeDiff / 30.0).clamp(0.0, double.infinity);
    const factors = [0.92, 0.85, 1.04, 0.96, 1.18, 1.08, 0.97];
    final maxBar = (dailyAvg * 1.2).clamp(1.0, double.infinity);
    trendPoints.assignAll([
      for (final f in factors)
        HomeTrendPoint(
          value: (dailyAvg * f).toStringAsFixed(1),
          barHeight: ((dailyAvg * f) / maxBar * 88.0).clamp(8.0, 88.0),
        ),
    ]);

    _updateBudgetMetrics();
  }

  void _onAppliancesUpdated(List<ApplianceEntity> entities) {
    if (isClosed) return;
    if (entities.isEmpty) {
      topAppliances.clear();
      if (_isDigitalPrepaid) {
        currentConsumptionKwh.value = '0';
        estimatedBillEgp.value = '0.00';
        tierStartKwh.value = '0';
        tierEndKwh.value = '50';
        previousMonthChange.value = '0%';
        trendPoints.clear();
        _latestCycleCost = 0.0;
        _updateBudgetMetrics();
      }
      return;
    }
    final items = entities.map((e) {
      final kwh =
          (e.ratedPowerWatts * e.quantity / 1000.0) *
          e.operatingHoursPerDay *
          e.operatingDaysPerMonth;
      return (entity: e, kwh: kwh > 0 && kwh.isFinite ? kwh : 0.0);
    }).sortedByDescending((item) => item.kwh);

    final totalKwh = items.sumBy((item) => item.kwh);
    topAppliances.assignAll(
      items.take(3).map((item) {
        final share = totalKwh > 0 ? ((item.kwh / totalKwh) * 100).round() : 0;
        return HomeTopApplianceItem(
          name: item.entity.name,
          category: item.entity.category,
          hoursPerDay: item.entity.operatingHoursPerDay,
          sharePercent: '$share%',
          energyKwh: item.kwh.toStringAsFixed(1),
        );
      }),
    );

    if (_isDigitalPrepaid) {
      const solver = EgyptianTariffSolver.defaultEgyptianResidential;
      final estBill = solver.kwhToCost(totalKwh);
      currentConsumptionKwh.value = totalKwh.toStringAsFixed(0);
      estimatedBillEgp.value = estBill.toStringAsFixed(2);
      _latestCycleCost = estBill;
      final bracketIndex = solver.tierIndexForKwh(totalKwh);
      final bracket = EgyptianTariffSolver.defaultTiers[bracketIndex];
      tierStartKwh.value = bracket.fromKwh.toInt().toString();
      tierEndKwh.value =
          bracket.toKwh.isInfinite ? '1000+' : bracket.toKwh.toInt().toString();
      previousMonthChange.value = '0%';
      final dailyAvg = (totalKwh / 30.0).clamp(0.0, double.infinity);
      const factors = [0.92, 0.85, 1.04, 0.96, 1.18, 1.08, 0.97];
      final maxBar = (dailyAvg * 1.2).clamp(1.0, double.infinity);
      trendPoints.assignAll([
        for (final f in factors)
          HomeTrendPoint(
            value: (dailyAvg * f).toStringAsFixed(1),
            barHeight: ((dailyAvg * f) / maxBar * 88.0).clamp(8.0, 88.0),
          ),
      ]);
      _updateBudgetMetrics();
    }
  }

  void _updateBudgetMetrics() {
    budgetSpentEgp.value = _latestCycleCost.toStringAsFixed(2);
    budgetLimitEgp.value = _monthlyCap.toStringAsFixed(0);
    if (_monthlyCap <= 0) {
      budgetProgress.value = 0.0;
      budgetPercent.value = '0%';
      budgetRemainingEgp.value = '0.00';
      showBudgetWarning.value = false;
      return;
    }
    final ratio = (_latestCycleCost / _monthlyCap).clamp(0.0, 1.0);
    final pct = ((_latestCycleCost / _monthlyCap) * 100).round();
    final remaining = (_monthlyCap - _latestCycleCost).clamp(0.0, double.infinity);
    budgetProgress.value = ratio;
    budgetPercent.value = '$pct%';
    budgetRemainingEgp.value = remaining.toStringAsFixed(2);
    showBudgetWarning.value = pct >= 80;
  }

  void _recomputeRemainingDays() {
    final now = DateTime.now();
    final cycleDay = _billingCycleStartDay.clamp(1, 28);
    final nextCycle = now.day >= cycleDay
        ? DateTime(now.year, now.month + 1, cycleDay)
        : DateTime(now.year, now.month, cycleDay);
    billingDaysRemaining.value =
        nextCycle.difference(now).inDays.clamp(0, 31).toString();
  }

  @override
  void onClose() {
    _activeMeterSub?.cancel();
    _readingsSub?.cancel();
    _appliancesSub?.cancel();
    _budgetSub?.cancel();
    super.onClose();
  }
}
