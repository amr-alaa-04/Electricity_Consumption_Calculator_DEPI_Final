import '../../domain/entities/analytics_dashboard_data.dart';
import '../../domain/entities/analytics_summary.dart';
import '../../domain/entities/appliance_breakdown.dart';
import '../../domain/entities/appliance_consumption.dart';
import '../../domain/entities/daily_consumption_point.dart';
import '../../domain/entities/savings_simulator_teaser.dart';

/// Supplies the illustrative sample values shown in the Screen 22 reference.
class AnalyticsDemoDataSource {
  const AnalyticsDemoDataSource();

  static final AnalyticsDashboardData _dashboardData = AnalyticsDashboardData(
    summary: const AnalyticsSummary(
      tariffTierNumber: 4,
      consumptionStatus: AnalyticsConsumptionStatus.stable,
      estimatedBalanceEgp: 446.55,
      dailyAverageKwh: 11.4,
      dailyCostEgp: 16.2,
      efficiencyScore: 84,
      efficiencyRating: AnalyticsEfficiencyRating.veryGood,
    ),
    dailyConsumption: const [
      DailyConsumptionPoint(
        weekday: AnalyticsWeekday.saturday,
        consumptionKwh: 10.2,
      ),
      DailyConsumptionPoint(
        weekday: AnalyticsWeekday.sunday,
        consumptionKwh: 11.8,
      ),
      DailyConsumptionPoint(
        weekday: AnalyticsWeekday.monday,
        consumptionKwh: 16.8,
        band: AnalyticsConsumptionBand.peak,
      ),
      DailyConsumptionPoint(
        weekday: AnalyticsWeekday.tuesday,
        consumptionKwh: 12.5,
        band: AnalyticsConsumptionBand.moderate,
      ),
      DailyConsumptionPoint(
        weekday: AnalyticsWeekday.wednesday,
        consumptionKwh: 9.7,
      ),
      DailyConsumptionPoint(
        weekday: AnalyticsWeekday.thursday,
        consumptionKwh: 13.1,
        band: AnalyticsConsumptionBand.moderate,
      ),
      DailyConsumptionPoint(
        weekday: AnalyticsWeekday.friday,
        consumptionKwh: 8.4,
      ),
    ],
    applianceBreakdown: ApplianceBreakdown(
      totalMonthlyConsumptionKwh: 342,
      appliances: const [
        ApplianceConsumption(
          type: AnalyticsApplianceType.livingRoomAirConditioner,
          name: 'Living room air conditioner',
          specification: '1.5 horsepower (1500 W) · 8 hours daily',
          monthlyConsumptionKwh: 143.6,
          estimatedCostEgp: 203.90,
          sharePercent: 42,
        ),
        ApplianceConsumption(
          type: AnalyticsApplianceType.refrigerator,
          name: 'Refrigerator',
          specification: '300 W continuous · A+ energy efficiency',
          monthlyConsumptionKwh: 88.9,
          estimatedCostEgp: 126.20,
          sharePercent: 26,
        ),
        ApplianceConsumption(
          type: AnalyticsApplianceType.waterHeater,
          name: 'Water heater',
          specification: '1200 W · 50 L capacity',
          monthlyConsumptionKwh: 47.8,
          estimatedCostEgp: 67.90,
          sharePercent: 14,
        ),
        ApplianceConsumption(
          type: AnalyticsApplianceType.washingMachine,
          name: 'Automatic washing machine',
          specification: '500 W · 4 cycles weekly',
          monthlyConsumptionKwh: 34.2,
          estimatedCostEgp: 48.55,
          sharePercent: 10,
        ),
        ApplianceConsumption(
          type: AnalyticsApplianceType.lightingAndTv,
          name: 'Lighting and TV',
          specification: 'Energy-saving LED · 55-inch smart TV',
          monthlyConsumptionKwh: 27.5,
          estimatedCostEgp: 38.95,
          sharePercent: 8,
        ),
      ],
    ),
    savingsSimulatorTeaser: const SavingsSimulatorTeaser(
      suggestedAirConditionerReductionHoursPerDay: 2,
      potentialMonthlySavingsEgp: 95,
    ),
  );

  Future<AnalyticsDashboardData> getDashboardData() async => _dashboardData;
}
