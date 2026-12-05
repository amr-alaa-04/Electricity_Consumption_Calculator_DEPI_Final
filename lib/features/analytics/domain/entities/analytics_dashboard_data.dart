import 'analytics_summary.dart';
import 'appliance_breakdown.dart';
import 'daily_consumption_point.dart';
import 'savings_simulator_teaser.dart';

/// Immutable data snapshot consumed by the Analytics presentation layer.
final class AnalyticsDashboardData {
  AnalyticsDashboardData({
    required this.summary,
    required List<DailyConsumptionPoint> dailyConsumption,
    required this.applianceBreakdown,
    required this.savingsSimulatorTeaser,
  }) : dailyConsumption = List.unmodifiable(dailyConsumption);

  final AnalyticsSummary summary;
  final List<DailyConsumptionPoint> dailyConsumption;
  final ApplianceBreakdown applianceBreakdown;
  final SavingsSimulatorTeaser savingsSimulatorTeaser;
}
