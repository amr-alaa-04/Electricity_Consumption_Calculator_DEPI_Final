import 'package:flutter_test/flutter_test.dart';
import 'package:electricity_consumption_calculator/features/analytics/data/datasources/analytics_demo_data_source.dart';
import 'package:electricity_consumption_calculator/features/analytics/data/repositories/demo_analytics_repository.dart';
import 'package:electricity_consumption_calculator/features/analytics/domain/entities/analytics_dashboard_data.dart';
import 'package:electricity_consumption_calculator/features/analytics/domain/entities/analytics_summary.dart';
import 'package:electricity_consumption_calculator/features/analytics/domain/entities/appliance_breakdown.dart';
import 'package:electricity_consumption_calculator/features/analytics/domain/entities/appliance_consumption.dart';
import 'package:electricity_consumption_calculator/features/analytics/domain/entities/daily_consumption_point.dart';
import 'package:electricity_consumption_calculator/features/analytics/domain/entities/savings_simulator_teaser.dart';

void main() {
  group('DemoAnalyticsRepository', () {
    final repository = DemoAnalyticsRepository(
      dataSource: const AnalyticsDemoDataSource(),
    );

    test('returns the expected summary values', () async {
      final data = await repository.getDashboardData();

      expect(data.summary.tariffTierNumber, 4);
      expect(data.summary.consumptionStatus, AnalyticsConsumptionStatus.stable);
      expect(data.summary.estimatedBalanceEgp, 446.55);
      expect(data.summary.dailyAverageKwh, 11.4);
      expect(data.summary.dailyCostEgp, 16.2);
      expect(data.summary.efficiencyScore, 84);
      expect(data.summary.efficiencyRating, AnalyticsEfficiencyRating.veryGood);
    });

    test('returns seven daily points with Monday highlighted as the peak', () async {
      final data = await repository.getDashboardData();
      final monday = data.dailyConsumption.singleWhere(
        (point) => point.weekday == AnalyticsWeekday.monday,
      );

      expect(data.dailyConsumption, hasLength(7));
      expect(
        data.dailyConsumption.map((point) => point.consumptionKwh),
        [10.2, 11.8, 16.8, 12.5, 9.7, 13.1, 8.4],
      );
      expect(monday.consumptionKwh, 16.8);
      expect(monday.isHighlightedPeak, isTrue);
      expect(monday.band, AnalyticsConsumptionBand.peak);
      expect(
        data.dailyConsumption
            .where((point) => point.band == AnalyticsConsumptionBand.moderate)
            .map((point) => point.weekday),
        [AnalyticsWeekday.tuesday, AnalyticsWeekday.thursday],
      );
      expect(
        data.dailyConsumption.where((point) => point.isHighlightedPeak),
        hasLength(1),
      );
    });

    test('returns five appliance rows totaling 342 kWh', () async {
      final breakdown = (await repository.getDashboardData()).applianceBreakdown;

      expect(breakdown.appliances, hasLength(5));
      expect(breakdown.totalMonthlyConsumptionKwh, 342);
      expect(
        breakdown.appliances
            .map((appliance) => appliance.monthlyConsumptionKwh)
            .reduce((total, value) => total + value),
        342,
      );
      expect(
        breakdown.appliances.map((appliance) => appliance.estimatedCostEgp),
        [203.90, 126.20, 67.90, 48.55, 38.95],
      );
      expect(
        breakdown.appliances.map((appliance) => appliance.sharePercent),
        [42, 26, 14, 10, 8],
      );
      expect(breakdown.appliances.first.specification, isNotNull);
    });

    test('returns illustrative savings simulator teaser values', () async {
      final teaser = (await repository.getDashboardData()).savingsSimulatorTeaser;

      expect(teaser.suggestedAirConditionerReductionHoursPerDay, 2);
      expect(teaser.potentialMonthlySavingsEgp, 95);
    });

    test('delegates dashboard retrieval to its configured data source', () async {
      final expectedData = AnalyticsDashboardData(
        summary: const AnalyticsSummary(
          tariffTierNumber: 1,
          consumptionStatus: AnalyticsConsumptionStatus.stable,
          estimatedBalanceEgp: 0,
          dailyAverageKwh: 0,
          dailyCostEgp: 0,
          efficiencyScore: 0,
          efficiencyRating: AnalyticsEfficiencyRating.veryGood,
        ),
        dailyConsumption: const [],
        applianceBreakdown: ApplianceBreakdown(
          totalMonthlyConsumptionKwh: 0,
          appliances: const <ApplianceConsumption>[],
        ),
        savingsSimulatorTeaser: const SavingsSimulatorTeaser(
          suggestedAirConditionerReductionHoursPerDay: 0,
          potentialMonthlySavingsEgp: 0,
        ),
      );
      final repository = DemoAnalyticsRepository(
        dataSource: _StubAnalyticsDataSource(expectedData),
      );

      expect(await repository.getDashboardData(), same(expectedData));
    });
  });
}

class _StubAnalyticsDataSource extends AnalyticsDemoDataSource {
  _StubAnalyticsDataSource(this.data);

  final AnalyticsDashboardData data;

  @override
  Future<AnalyticsDashboardData> getDashboardData() async => data;
}
