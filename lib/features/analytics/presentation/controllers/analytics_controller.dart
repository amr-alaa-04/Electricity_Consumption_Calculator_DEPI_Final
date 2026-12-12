import 'dart:async';

import 'package:dartx/dartx.dart';
import 'package:get/get.dart';

import '../../../../core/database/active_meter_controller.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/entities/reading_record_entity.dart';
import '../../../appliances/data/repositories/floor_appliance_repository.dart';
import '../../../appliances/domain/entities/appliance_category.dart';
import '../../../budget/services/egyptian_tariff_solver.dart';
import '../../data/datasources/analytics_demo_data_source.dart';
import '../../data/repositories/demo_analytics_repository.dart';
import '../../domain/entities/analytics_dashboard_data.dart';
import '../../domain/entities/analytics_summary.dart';
import '../../domain/entities/appliance_breakdown.dart';
import '../../domain/entities/appliance_consumption.dart';
import '../../domain/entities/daily_consumption_point.dart';
import '../../domain/entities/savings_simulator_teaser.dart';
import '../../domain/repositories/analytics_repository.dart';

/// Binding that lazily registers [AnalyticsController].
class AnalyticsBinding extends Bindings {
  AnalyticsBinding({this.repository});

  final AnalyticsRepository? repository;

  @override
  void dependencies() {
    Get.lazyPut<AnalyticsController>(
      () => AnalyticsController(repository: repository),
    );
  }
}

/// Manages analytics dashboard loading state and data.
class AnalyticsController extends GetxController {
  AnalyticsController({AnalyticsRepository? repository})
    : _repository =
          repository ??
          DemoAnalyticsRepository(dataSource: const AnalyticsDemoDataSource());

  final AnalyticsRepository _repository;

  final isLoading = true.obs;
  final hasError = false.obs;
  final dashboardData = Rxn<AnalyticsDashboardData>();
  Worker? _meterWorker;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<ActiveMeterController>()) {
      _meterWorker = ever(
        Get.find<ActiveMeterController>().activeMeter,
        (_) => unawaited(loadDashboardData()),
      );
    }
    loadDashboardData();
  }

  @override
  void onClose() {
    _meterWorker?.dispose();
    super.onClose();
  }

  Future<void> loadDashboardData() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      final base = await _repository.getDashboardData();
      if (isClosed) return;
      if (Get.isRegistered<AppDatabase>()) {
        final db = Get.find<AppDatabase>();
        final meter =
            (Get.isRegistered<ActiveMeterController>()
                ? Get.find<ActiveMeterController>().activeMeter.value
                : null) ??
            await db.meterDao.getActiveMeter();
        final meterId = meter?.id;
        final isDigital =
            (meter?.meterType.toLowerCase() ?? 'mechanical') == 'digital';
        final readings = meterId != null
            ? await db.readingDao.getReadingsByMeter(meterId)
            : const <ReadingRecordEntity>[];
        final applianceData =
            await FloorApplianceRepository(db).getDashboardData();
        final budget = meterId != null
            ? await db.budgetDao.getBudgetForMeter(meterId)
            : null;
        if (isClosed) return;

        final cycleDay = (budget?.billingCycleStartDay ?? 1).clamp(1, 28);
        final now = DateTime.now();
        final cycleStart = now.day >= cycleDay
            ? DateTime(now.year, now.month, cycleDay)
            : DateTime(now.year, now.month - 1, cycleDay);
        final cycleStartMs = cycleStart.millisecondsSinceEpoch;
        final elapsedCalendarDays =
            (now.difference(cycleStart).inDays + 1).clamp(1, 31);

        final solver = EgyptianTariffSolver.defaultEgyptianResidential;

        final AnalyticsSummary summary;
        if (isDigital) {
          final totalKwh = applianceData.appliances.sumBy(
            (a) => a.monthlyConsumptionKwh,
          );
          final safeKwh = totalKwh < 0 || !totalKwh.isFinite ? 0.0 : totalKwh;
          final estCost = solver.kwhToCost(safeKwh);
          final tier = solver.tierIndexForKwh(safeKwh) + 1;
          final score = (100 - (tier - 1) * 10).clamp(40, 100);
          summary = AnalyticsSummary(
            tariffTierNumber: tier,
            consumptionStatus: AnalyticsConsumptionStatus.stable,
            estimatedBalanceEgp: estCost,
            dailyAverageKwh: safeKwh / 30.0,
            dailyCostEgp: estCost / 30.0,
            efficiencyScore: score,
            efficiencyRating: AnalyticsEfficiencyRating.veryGood,
          );
        } else if (readings.isNotEmpty) {
          final cycleReadings = readings
              .where((r) => !r.isBaseline && r.readingDate >= cycleStartMs)
              .toList(growable: false);
          final cycleDeltaKwh = cycleReadings.sumBy(
            (r) => r.consumptionDifference > 0 ? r.consumptionDifference : 0.0,
          );
          final safeCycleKwh =
              cycleDeltaKwh < 0 || !cycleDeltaKwh.isFinite ? 0.0 : cycleDeltaKwh;
          final cycleCost = solver.kwhToCost(safeCycleKwh);
          final dailyAvg =
              (safeCycleKwh / elapsedCalendarDays).clamp(0.0, double.infinity);
          final dailyCost =
              (cycleCost / elapsedCalendarDays).clamp(0.0, double.infinity);
          final tier = safeCycleKwh > 0
              ? solver.tierIndexForKwh(safeCycleKwh) + 1
              : (readings.first.tariffTier > 0 ? readings.first.tariffTier : 1);
          final score = (100 - (tier - 1) * 10).clamp(40, 100);
          summary = AnalyticsSummary(
            tariffTierNumber: tier,
            consumptionStatus: AnalyticsConsumptionStatus.stable,
            estimatedBalanceEgp: cycleCost,
            dailyAverageKwh: dailyAvg,
            dailyCostEgp: dailyCost,
            efficiencyScore: score,
            efficiencyRating: AnalyticsEfficiencyRating.veryGood,
          );
        } else {
          summary = const AnalyticsSummary(
            tariffTierNumber: 1,
            consumptionStatus: AnalyticsConsumptionStatus.stable,
            estimatedBalanceEgp: 0.0,
            dailyAverageKwh: 0.0,
            dailyCostEgp: 0.0,
            efficiencyScore: 100,
            efficiencyRating: AnalyticsEfficiencyRating.veryGood,
          );
        }

        final dailyConsumption = readings.isNotEmpty
            ? _buildDailySeriesFromReadings(readings)
            : const <DailyConsumptionPoint>[];

        final applianceBreakdown = applianceData.appliances.isNotEmpty
            ? _buildApplianceBreakdown(applianceData.appliances)
            : ApplianceBreakdown(
                totalMonthlyConsumptionKwh: 0.0,
                appliances: const [],
              );

        final potentialSavings = applianceBreakdown.appliances.isNotEmpty
            ? double.parse(
                (applianceBreakdown.appliances.first.estimatedCostEgp * 0.15)
                    .toStringAsFixed(0),
              )
            : 0.0;

        dashboardData.value = AnalyticsDashboardData(
          summary: summary,
          dailyConsumption: dailyConsumption,
          applianceBreakdown: applianceBreakdown,
          savingsSimulatorTeaser: SavingsSimulatorTeaser(
            suggestedAirConditionerReductionHoursPerDay:
                applianceBreakdown.appliances.isNotEmpty ? 1.0 : 0.0,
            potentialMonthlySavingsEgp: potentialSavings,
          ),
        );
        return;
      }
      dashboardData.value = base;
    } catch (_) {
      if (!isClosed) {
        hasError.value = true;
      }
    } finally {
      if (!isClosed) {
        isLoading.value = false;
      }
    }
  }

  List<DailyConsumptionPoint> _buildDailySeriesFromReadings(
    List<ReadingRecordEntity> readings,
  ) {
    // Only include non-baseline readings from the last 7 calendar days so
    // multiple weeks don't pile into the same weekday bucket.
    final now = DateTime.now();
    final cutoffDate = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 6));
    final cutoffMs = cutoffDate.millisecondsSinceEpoch;

    final byDate = <String, ({DateTime date, double kwh})>{};
    for (final r in readings) {
      if (r.isBaseline || r.readingDate < cutoffMs) continue;
      final delta = r.consumptionDifference;
      if (!delta.isFinite || delta <= 0) continue;
      final dt = DateTime.fromMillisecondsSinceEpoch(r.readingDate);
      final key =
          '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
      final existing = byDate[key];
      byDate[key] = (
        date: DateTime(dt.year, dt.month, dt.day),
        kwh: (existing?.kwh ?? 0.0) + delta,
      );
    }

    // Aggregate into weekday buckets (Saturday..Friday) for the bar chart.
    final weekdayTotals = <AnalyticsWeekday, double>{
      for (final w in AnalyticsWeekday.values) w: 0.0,
    };
    for (final bucket in byDate.values) {
      final wd = switch (bucket.date.weekday) {
        DateTime.saturday => AnalyticsWeekday.saturday,
        DateTime.sunday => AnalyticsWeekday.sunday,
        DateTime.monday => AnalyticsWeekday.monday,
        DateTime.tuesday => AnalyticsWeekday.tuesday,
        DateTime.wednesday => AnalyticsWeekday.wednesday,
        DateTime.thursday => AnalyticsWeekday.thursday,
        DateTime.friday => AnalyticsWeekday.friday,
        _ => AnalyticsWeekday.saturday,
      };
      weekdayTotals[wd] = (weekdayTotals[wd] ?? 0.0) + bucket.kwh;
    }

    final maxKwh = weekdayTotals.values.max() ?? 0.0;
    AnalyticsWeekday? peakWeekday;
    if (maxKwh > 0) {
      for (final wd in AnalyticsWeekday.values) {
        if ((weekdayTotals[wd] ?? 0.0) == maxKwh) {
          peakWeekday = wd;
          break;
        }
      }
    }
    return [
      for (final wd in AnalyticsWeekday.values)
        () {
          final kwh = double.parse((weekdayTotals[wd] ?? 0.0).toStringAsFixed(1));
          final band = wd == peakWeekday
              ? AnalyticsConsumptionBand.peak
              : (maxKwh > 0 && kwh >= maxKwh * 0.55
                    ? AnalyticsConsumptionBand.moderate
                    : AnalyticsConsumptionBand.economical);
          return DailyConsumptionPoint(
            weekday: wd,
            consumptionKwh: kwh,
            band: band,
          );
        }(),
    ];
  }

  ApplianceBreakdown _buildApplianceBreakdown(List<dynamic> appliances) {
    final sorted = appliances
        .sortedByDescending((a) => (a.monthlyConsumptionKwh as num).toDouble())
        .toList(growable: false);
    final totalKwh = sorted.sumBy(
      (a) => (a.monthlyConsumptionKwh as num).toDouble(),
    );
    final rows = sorted.map((a) {
      final kwh = (a.monthlyConsumptionKwh as num).toDouble();
      final cost = (a.monthlyEstimatedCostEgp as num).toDouble();
      final share = totalKwh > 0 ? ((kwh / totalKwh) * 100.0).clamp(0.0, 100.0) : 0.0;
      final type = switch (a.category as ApplianceCategory) {
        ApplianceCategory.cooling => AnalyticsApplianceType.livingRoomAirConditioner,
        ApplianceCategory.refrigeration => AnalyticsApplianceType.refrigerator,
        ApplianceCategory.heating => AnalyticsApplianceType.waterHeater,
        ApplianceCategory.other ||
        ApplianceCategory.waterPumps => AnalyticsApplianceType.washingMachine,
        ApplianceCategory.lighting ||
        ApplianceCategory.entertainment ||
        ApplianceCategory.cooking => AnalyticsApplianceType.lightingAndTv,
      };
      return ApplianceConsumption(
        type: type,
        name: a.name as String,
        specification: '${(a.ratedPowerWatts as num).round()}W',
        monthlyConsumptionKwh: kwh,
        estimatedCostEgp: cost,
        sharePercent: share,
      );
    }).toList(growable: false);
    return ApplianceBreakdown(
      totalMonthlyConsumptionKwh: totalKwh,
      appliances: rows,
    );
  }
}
