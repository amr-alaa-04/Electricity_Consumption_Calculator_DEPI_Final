import '../../domain/entities/reading_record.dart';
import '../../domain/entities/reading_history_overview.dart';

/// Supplies the three illustrative history records present in the Screen 16
/// design reference. It intentionally does not fabricate the other 11 records.
class ReadingHistoryDemoDataSource {
  const ReadingHistoryDemoDataSource();

  static final _overview = ReadingHistoryOverview(
    activeMeterNumber: '389201',
    totalReadingCount: 14,
    isAutomaticallyUpdated: true,
    recommendedReadingDate: DateTime(2023, 11, 15),
    daysRemaining: 6,
  );

  ReadingHistoryOverview get overview => _overview;

  static final List<ReadingRecord> _records = List.unmodifiable([
    ReadingRecord(
      id: 'reading-2023-10',
      meterId: '389201',
      currentReading: 14892,
      readingDate: DateTime(2023, 10, 15),
      billingCycle: '10/2023',
      previousReading: 14550,
      previousReadingDate: DateTime(2023, 9, 15),
      consumptionDifference: 342,
      estimatedBillCostEgp: 485.50,
      tariffTier: 4,
      inputMethod: ReadingInputMethod.cameraOcr,
      averageDailyConsumptionKwh: 11.4,
      additionalFeesEgp: 18.50,
      ocrConfidencePercent: 99.2,
    ),
    ReadingRecord(
      id: 'reading-2023-09',
      meterId: '389201',
      currentReading: 14550,
      readingDate: DateTime(2023, 9, 15),
      billingCycle: '09/2023',
      previousReading: 14255,
      previousReadingDate: DateTime(2023, 8, 15),
      consumptionDifference: 295,
      estimatedBillCostEgp: 388.20,
      tariffTier: 3,
      inputMethod: ReadingInputMethod.manual,
      averageDailyConsumptionKwh: 9.5,
      consumptionDecreasePercent: 22.3,
    ),
    ReadingRecord(
      id: 'reading-2023-08',
      meterId: '389201',
      currentReading: 14255,
      readingDate: DateTime(2023, 8, 15),
      billingCycle: '08/2023',
      previousReading: 13875,
      previousReadingDate: DateTime(2023, 7, 15),
      consumptionDifference: 380,
      estimatedBillCostEgp: 540.00,
      tariffTier: 4,
      inputMethod: ReadingInputMethod.voice,
      averageDailyConsumptionKwh: 12.2,
      comparisonNote: 'تشغيل مستمر لمكيفات الهواء',
    ),
  ]);

  /// Returns the available illustrative records in descending date order.
  Future<List<ReadingRecord>> getReadingRecords() async => _records;
}
