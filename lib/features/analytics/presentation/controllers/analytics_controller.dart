import 'package:dartx/dartx.dart';
import 'package:get/get.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/entities/reading_record_entity.dart';
import '../../../appliances/data/repositories/floor_appliance_repository.dart';
import '../../../appliances/domain/entities/appliance_category.dart';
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
  AnalyticsBinding({AnalyticsRepository? repository}) : _repository = repository;

  final AnalyticsRepository? _repository;

  @override
  void dependencies() {
    Get.lazyPut<AnalyticsController>(
      () => AnalyticsController(repository: _repository),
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

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      final base = await _repository.getDashboardData();
      if (Get.isRegistered<AppDatabase>()) {
        final db = Get.find<AppDatabase>();
        final meter = await db.meterDao.getActiveMeter();
        final readings =
            await db.readingDao.getReadingsByMeter(meter?.id ?? 1);
        final applianceData =
            await FloorApplianceRepository(db).getDashboardData();

        final summary = readings.isNotEmpty
            ? () {
                final latest = readings.first;
                final nonBaseline =
                    readings.where((r) => !r.isBaseline).toList(growable: false);
                final totalDeltaKwh =
                    nonBaseline.sumBy((r) => r.consumptionDifference);
                final totalDeltaCost =
                    nonBaseline.sumBy((r) => r.estimatedBillCostEgp);
                final totalDays = nonBaseline.isEmpty
                    ? 1
                    : nonBaseline
                          .sumBy((r) => r.daysElapsed > 0 ? r.daysElapsed : 1)
                          .clamp(1, 3650);
                final dailyAvg = (totalDeltaKwh / totalDays)
                    .clamp(0.0, double.infinity);
                final dailyCost = (totalDeltaCost / totalDays)
                    .clamp(0.0, double.infinity);
                final tier = latest.tariffTier > 0 ? latest.tariffTier : 1;
                final score = (100 - (tier - 1) * 10).clamp(40, 100);
                return AnalyticsSummary(
                  tariffTierNumber: tier,
                  consumptionStatus: AnalyticsConsumptionStatus.stable,
                  estimatedBalanceEgp: totalDeltaCost >= 0 ? totalDeltaCost : 0.0,
                  dailyAverageKwh: dailyAvg,
                  dailyCostEgp: dailyCost,
                  efficiencyScore: score,
                  efficiencyRating: AnalyticsEfficiencyRating.veryGood,
                );
              }()
            : const AnalyticsSummary(
                tariffTierNumber: 1,
                consumptionStatus: AnalyticsConsumptionStatus.stable,
                estimatedBalanceEgp: 0.0,
                dailyAverageKwh: 0.0,
                dailyCostEgp: 0.0,
                efficiencyScore: 100,
                efficiencyRating: AnalyticsEfficiencyRating.veryGood,
              );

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
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  List<DailyConsumptionPoint> _buildDailySeriesFromReadings(
    List<ReadingRecordEntity> readings,
  ) {
    // Group same-day readings by yyyy-MM-dd and sum deltaKwh into each calendar day.
    final byDate = <String, ({DateTime date, double kwh})>{};
    for (final r in readings) {
      final dt = DateTime.fromMillisecondsSinceEpoch(r.readingDate);
      final key =
          '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
      final existing = byDate[key];
      byDate[key] = (
        date: DateTime(dt.year, dt.month, dt.day),
        kwh: (existing?.kwh ?? 0.0) + r.consumptionDifference,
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
    return [
      for (final wd in AnalyticsWeekday.values)
        () {
          final kwh = double.parse((weekdayTotals[wd] ?? 0.0).toStringAsFixed(1));
          final band = maxKwh > 0 && kwh >= maxKwh * 0.85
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
