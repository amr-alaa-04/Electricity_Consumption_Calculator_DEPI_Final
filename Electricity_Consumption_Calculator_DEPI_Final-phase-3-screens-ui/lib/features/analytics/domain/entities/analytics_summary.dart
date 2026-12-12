/// Summary metrics displayed at the top of the Analytics screen.
enum AnalyticsConsumptionStatus { stable }

/// Qualitative efficiency score labels supplied with an analytics summary.
enum AnalyticsEfficiencyRating { veryGood }

final class AnalyticsSummary {
  const AnalyticsSummary({
    required this.tariffTierNumber,
    required this.consumptionStatus,
    required this.estimatedBalanceEgp,
    required this.dailyAverageKwh,
    required this.dailyCostEgp,
    required this.efficiencyScore,
    required this.efficiencyRating,
  }) : assert(tariffTierNumber > 0),
       assert(estimatedBalanceEgp >= 0),
       assert(dailyAverageKwh >= 0),
       assert(dailyCostEgp >= 0),
       assert(efficiencyScore >= 0 && efficiencyScore <= 100);

  final int tariffTierNumber;
  final AnalyticsConsumptionStatus consumptionStatus;
  final double estimatedBalanceEgp;
  final double dailyAverageKwh;
  final double dailyCostEgp;
  final int efficiencyScore;
  final AnalyticsEfficiencyRating efficiencyRating;
}
