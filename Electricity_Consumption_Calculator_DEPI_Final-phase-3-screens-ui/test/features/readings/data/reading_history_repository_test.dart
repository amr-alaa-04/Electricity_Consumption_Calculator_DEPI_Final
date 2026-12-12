import 'package:flutter_test/flutter_test.dart';
import 'package:electricity_consumption_calculator/features/readings/data/datasources/reading_history_demo_data_source.dart';
import 'package:electricity_consumption_calculator/features/readings/data/repositories/demo_reading_history_repository.dart';
import 'package:electricity_consumption_calculator/features/readings/domain/entities/reading_record.dart';

void main() {
  group('ReadingHistoryDemoDataSource', () {
    const dataSource = ReadingHistoryDemoDataSource();

    test('returns only the three sample records from the design', () async {
      final records = await dataSource.getReadingRecords();

      expect(records, hasLength(3));
      expect(records.map((record) => record.billingCycle), [
        '10/2023',
        '09/2023',
        '08/2023',
      ]);
      expect(records.map((record) => record.currentReading), [
        14892,
        14550,
        14255,
      ]);
    });

    test('sample consumption matches current minus previous reading', () async {
      final records = await dataSource.getReadingRecords();

      for (final record in records) {
        expect(
          record.consumptionDifference,
          record.currentReading - record.previousReading,
        );
      }
    });

    test('uses typed input methods and supplies the reference details', () async {
      final records = await dataSource.getReadingRecords();

      expect(
        records.map((record) => record.inputMethod),
        [ReadingInputMethod.cameraOcr, ReadingInputMethod.manual, ReadingInputMethod.voice],
      );
      expect(records.first.estimatedBillCostEgp, 485.50);
      expect(records.first.tariffTier, 4);
      expect(records.first.averageDailyConsumptionKwh, 11.4);
      expect(records.first.additionalFeesEgp, 18.50);
      expect(records.first.ocrConfidencePercent, 99.2);
      expect(records[1].consumptionDecreasePercent, 22.3);
      expect(records.last.comparisonNote, contains('مكيفات الهواء'));
    });
  });

  test('repository retrieves records from its configured data source', () async {
    final configuredRecord = ReadingRecord(
      id: 'configured-record',
      meterId: 'meter-test',
      currentReading: 10,
      readingDate: DateTime(2024, 1, 1),
      billingCycle: '01/2024',
      previousReading: 8,
      previousReadingDate: DateTime(2023, 12, 1),
      consumptionDifference: 2,
      estimatedBillCostEgp: 3,
      tariffTier: 1,
      inputMethod: ReadingInputMethod.simulator,
    );
    final dataSource = _StubReadingHistoryDataSource([configuredRecord]);
    final repository = DemoReadingHistoryRepository(dataSource: dataSource);

    final records = await repository.getReadingRecords();

    expect(records, [configuredRecord]);
  });
}

class _StubReadingHistoryDataSource extends ReadingHistoryDemoDataSource {
  _StubReadingHistoryDataSource(this.records);

  final List<ReadingRecord> records;

  @override
  Future<List<ReadingRecord>> getReadingRecords() async => records;
}
