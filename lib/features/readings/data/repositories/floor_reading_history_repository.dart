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
    final meterNumber = (activeMeter?.meterNumber.isNotEmpty ?? false)
        ? activeMeter!.meterNumber
        : '--';
    return entities.map((e) => toDomain(e, meterNumber: meterNumber)).toList(growable: false);
  }

  Stream<List<ReadingRecord>> watchReadingRecords() async* {
    final activeMeter = await _db.meterDao.getActiveMeter();
    final meterId = activeMeter?.id ?? 1;
    final meterNumber = (activeMeter?.meterNumber.isNotEmpty ?? false)
        ? activeMeter!.meterNumber
        : '--';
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
    final safeCurrent =
        e.currentReading.isFinite && e.currentReading >= 0 ? e.currentReading : 0.0;
    final safePrevious =
        e.previousReading.isFinite && e.previousReading >= 0 ? e.previousReading : 0.0;
    final safeDiff = e.consumptionDifference.isFinite && e.consumptionDifference >= 0
        ? e.consumptionDifference
        : 0.0;
    final safeCost = e.estimatedBillCostEgp.isFinite && e.estimatedBillCostEgp >= 0
        ? e.estimatedBillCostEgp
        : 0.0;
    final safeTier = e.tariffTier.clamp(1, 7);
    final safeMeterId = meterNumber.trim().isNotEmpty ? meterNumber : '--';
    final safeCycle = e.billingCycle.trim().isNotEmpty ? e.billingCycle : '--';
    final safeOcr = e.ocrConfidencePercent?.clamp(0.0, 100.0).toDouble();
    return ReadingRecord(
      id: '${e.id ?? 0}',
      meterId: safeMeterId,
      currentReading: safeCurrent,
      readingDate: DateTime.fromMillisecondsSinceEpoch(e.readingDate),
      billingCycle: safeCycle,
      previousReading: safePrevious,
      previousReadingDate: DateTime.fromMillisecondsSinceEpoch(e.previousReadingDate),
      consumptionDifference: safeDiff,
      estimatedBillCostEgp: safeCost,
      tariffTier: safeTier,
      inputMethod: method,
      ocrConfidencePercent: safeOcr,
      comparisonNote: e.notes,
    );
  }
}
