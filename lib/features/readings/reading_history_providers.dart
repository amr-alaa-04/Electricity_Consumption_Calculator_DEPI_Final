import 'package:dartx/dartx.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/datasources/reading_history_demo_data_source.dart';
import 'data/repositories/demo_reading_history_repository.dart';
import 'domain/entities/reading_history_overview.dart';
import 'domain/entities/reading_record.dart';
import 'domain/repositories/reading_history_repository.dart';

/// Composition boundary for the current Reading History data source.
final readingHistoryDemoDataSourceProvider = Provider<ReadingHistoryDemoDataSource>(
  (ref) => const ReadingHistoryDemoDataSource(),
);

/// Presentation-facing repository dependency; screens depend on its contract.
final readingHistoryRepositoryProvider = Provider<ReadingHistoryRepository>(
  (ref) => DemoReadingHistoryRepository(
    dataSource: ref.watch(readingHistoryDemoDataSourceProvider),
  ),
);

/// Loads records through [ReadingHistoryRepository], not through the demo
/// source directly.
final readingHistoryRecordsProvider = FutureProvider<List<ReadingRecord>>(
  (ref) async {
    final records = await ref.watch(readingHistoryRepositoryProvider).getReadingRecords();
    return records.sortedByDescending((record) => record.readingDate);
  },
);

/// Exposes illustrative summary metadata separately from the three sample rows.
final readingHistoryOverviewProvider = Provider<ReadingHistoryOverview>(
  (ref) => ref.watch(readingHistoryDemoDataSourceProvider).overview,
);
