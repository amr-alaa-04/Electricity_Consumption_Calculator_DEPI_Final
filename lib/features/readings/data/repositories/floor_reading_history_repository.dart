import '../../../../core/database/app_database.dart';
import '../../../../core/database/entities/reading_record_entity.dart';
import '../../domain/entities/reading_record.dart';
import '../../domain/repositories/reading_history_repository.dart';

/// Floor SQLite-backed implementation of [ReadingHistoryRepository].
class FloorReadingHistoryRepository implements ReadingHistoryRepository {
  FloorReadingHistoryRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<ReadingRecord>> getReadingRecords() async {
    final activeMeter = await _db.meterDao.getActiveMeter();
    final meterId = activeMeter?.id ?? 1;
    final entities = await _db.readingDao.getReadingsByMeter(meterId);
    final meterNumber = activeMeter?.meterNumber ?? '48291038';
    return entities.map((e) => toDomain(e, meterNumber: meterNumber)).toList(growable: false);
  }

  Stream<List<ReadingRecord>> watchReadingRecords() async* {
    final activeMeter = await _db.meterDao.getActiveMeter();
    final meterId = activeMeter?.id ?? 1;
    final meterNumber = activeMeter?.meterNumber ?? '48291038';
    yield* _db.readingDao.watchReadingsByMeter(meterId).map(
      (entities) =>
          entities.map((e) => toDomain(e, meterNumber: meterNumber)).toList(growable: false),
    );
  }

  Future<int> saveNewReading({
    required double currentReading,
    required double previousReading,
    required DateTime recordedAt,
    required DateTime previousReadingDate,
    required ReadingInputMethod inputMethod,
    required double estimatedBillCostEgp,
    required int tariffTier,
    int daysElapsed = 0,
    bool isBaseline = false,
    double? consumptionDifferenceOverride,
    String? notes,
  }) async {
    final activeMeter = await _db.meterDao.getActiveMeter();
    final meterId = activeMeter?.id ?? 1;
    final diff =
        consumptionDifferenceOverride ??
        (isBaseline
            ? 0.0
            : (currentReading - previousReading).clamp(0.0, double.infinity));
    final cycle = '${recordedAt.month.toString().padLeft(2, '0')}/${recordedAt.year}';

    final id = await _db.readingDao.insertReading(
      ReadingRecordEntity(
        meterId: meterId,
        currentReading: currentReading,
        previousReading: previousReading,
        readingDate: recordedAt.millisecondsSinceEpoch,
        previousReadingDate: previousReadingDate.millisecondsSinceEpoch,
        billingCycle: cycle,
        consumptionDifference: diff,
        estimatedBillCostEgp: estimatedBillCostEgp,
        tariffTier: tariffTier,
        inputMethod: inputMethod.name,
        daysElapsed: daysElapsed,
        isBaseline: isBaseline,
        notes: notes,
      ),
    );
    await _db.enforceSixMonthRetention();
    return id;
  }

  Future<void> deleteReadingById(String id) async {
    final parsed = int.tryParse(id);
    if (parsed == null) return;
    await _db.readingDao.deleteReadingById(parsed);
  }

  static ReadingRecord toDomain(
    ReadingRecordEntity e, {
    required String meterNumber,
  }) {
    final method = ReadingInputMethod.values.firstWhere(
      (m) => m.name == e.inputMethod,
      orElse: () => ReadingInputMethod.manual,
    );
    return ReadingRecord(
      id: '${e.id ?? 0}',
      meterId: meterNumber,
      currentReading: e.currentReading,
      readingDate: DateTime.fromMillisecondsSinceEpoch(e.readingDate),
      billingCycle: e.billingCycle,
      previousReading: e.previousReading,
      previousReadingDate: DateTime.fromMillisecondsSinceEpoch(e.previousReadingDate),
      consumptionDifference: e.consumptionDifference,
      estimatedBillCostEgp: e.estimatedBillCostEgp,
      tariffTier: e.tariffTier,
      inputMethod: method,
      ocrConfidencePercent: e.ocrConfidencePercent,
      comparisonNote: e.notes,
    );
  }
}
