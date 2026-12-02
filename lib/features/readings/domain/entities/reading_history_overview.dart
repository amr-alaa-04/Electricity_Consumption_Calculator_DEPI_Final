/// Illustrative summary values shown above the Reading History list.
///
/// [totalReadingCount] describes the full history, while the currently
/// available demo source intentionally contains only three example records.
final class ReadingHistoryOverview {
  const ReadingHistoryOverview({
    required this.activeMeterNumber,
    required this.totalReadingCount,
    required this.isAutomaticallyUpdated,
    required this.recommendedReadingDate,
    required this.daysRemaining,
  }) : assert(activeMeterNumber != ''),
       assert(totalReadingCount >= 0),
       assert(daysRemaining >= 0);

  final String activeMeterNumber;
  final int totalReadingCount;
  final bool isAutomaticallyUpdated;
  final DateTime recommendedReadingDate;
  final int daysRemaining;
}
