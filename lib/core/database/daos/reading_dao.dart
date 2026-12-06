import 'package:floor/floor.dart';

import '../entities/reading_record_entity.dart';

@dao
abstract class ReadingDao {
  @Query('SELECT * FROM reading_records ORDER BY readingDate DESC')
  Stream<List<ReadingRecordEntity>> watchAllReadings();

  @Query('SELECT * FROM reading_records ORDER BY readingDate DESC')
  Future<List<ReadingRecordEntity>> getAllReadings();

  @Query('SELECT * FROM reading_records WHERE meterId = :meterId ORDER BY readingDate DESC')
  Stream<List<ReadingRecordEntity>> watchReadingsByMeter(int meterId);

  @Query('SELECT * FROM reading_records WHERE meterId = :meterId ORDER BY readingDate DESC')
  Future<List<ReadingRecordEntity>> getReadingsByMeter(int meterId);

  @Query('DELETE FROM reading_records WHERE meterId = :meterId')
  Future<void> deleteReadingsByMeter(int meterId);

  @Query('SELECT * FROM reading_records WHERE billingCycle = :cycle ORDER BY readingDate DESC')
  Stream<List<ReadingRecordEntity>> watchReadingsByCycle(String cycle);

  @insert
  Future<int> insertReading(ReadingRecordEntity reading);

  @update
  Future<void> updateReading(ReadingRecordEntity reading);

  @delete
  Future<void> deleteReading(ReadingRecordEntity reading);

  @Query('DELETE FROM reading_records WHERE id = :id')
  Future<void> deleteReadingById(int id);

  @Query('DELETE FROM reading_records WHERE readingDate < :cutoffEpochMs')
  Future<int?> deleteReadingsOlderThan(int cutoffEpochMs);
}
