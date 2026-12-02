import '../entities/reading_record.dart';

/// Retrieves historical meter readings without exposing their data source.
abstract interface class ReadingHistoryRepository {
  Future<List<ReadingRecord>> getReadingRecords();
}
