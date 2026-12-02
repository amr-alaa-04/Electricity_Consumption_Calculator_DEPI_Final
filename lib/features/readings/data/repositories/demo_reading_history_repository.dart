import '../../domain/entities/reading_record.dart';
import '../../domain/repositories/reading_history_repository.dart';
import '../datasources/reading_history_demo_data_source.dart';

/// Demo implementation of [ReadingHistoryRepository].
///
/// The source is injected so another data source can replace it without
/// changing consumers of the repository contract.
final class DemoReadingHistoryRepository implements ReadingHistoryRepository {
  const DemoReadingHistoryRepository({required this.dataSource});

  final ReadingHistoryDemoDataSource dataSource;

  @override
  Future<List<ReadingRecord>> getReadingRecords() => dataSource.getReadingRecords();
}
