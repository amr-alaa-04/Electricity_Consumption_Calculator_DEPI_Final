/// Weekday order used by the Screen 22 weekly consumption chart.
enum AnalyticsWeekday { saturday, sunday, monday, tuesday, wednesday, thursday, friday }

/// Visual consumption category supplied with a daily chart point.
enum AnalyticsConsumptionBand { economical, moderate, peak }

/// Consumption recorded for a single weekday.
final class DailyConsumptionPoint {
  const DailyConsumptionPoint({
    required this.weekday,
    required this.consumptionKwh,
    this.band = AnalyticsConsumptionBand.economical,
  }) : assert(consumptionKwh >= 0);

  final AnalyticsWeekday weekday;
  final double consumptionKwh;
  final AnalyticsConsumptionBand band;

  bool get isHighlightedPeak => band == AnalyticsConsumptionBand.peak;
}
