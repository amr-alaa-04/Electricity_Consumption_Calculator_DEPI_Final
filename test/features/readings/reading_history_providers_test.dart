import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:electricity_consumption_calculator/features/readings/data/datasources/reading_history_demo_data_source.dart';
import 'package:electricity_consumption_calculator/features/readings/domain/entities/reading_record.dart';
import 'package:electricity_consumption_calculator/features/readings/domain/repositories/reading_history_repository.dart';
import 'package:electricity_consumption_calculator/features/readings/reading_history_providers.dart';

void main() {
  test('demo provider returns three samples and overview retains total of 14', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final records = await container.read(readingHistoryRecordsProvider.future);
    final overview = container.read(readingHistoryOverviewProvider);

    expect(records, hasLength(3));
    expect(overview.totalReadingCount, 14);
    expect(overview.totalReadingCount, isNot(records.length));
  });

  test('records provider sorts repository results newest first', () async {
    final records = await const ReadingHistoryDemoDataSource().getReadingRecords();
    final container = ProviderContainer(
      overrides: [
        readingHistoryRepositoryProvider.overrideWithValue(
          _FakeReadingHistoryRepository(
            () async => [
              records.last,
              records.first,
              records[1],
            ],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final sorted = await container.read(readingHistoryRecordsProvider.future);

    expect(sorted.map((record) => record.billingCycle), [
      '10/2023',
      '09/2023',
      '08/2023',
    ]);
  });

  test('records provider exposes loading then data states', () async {
    final completer = Completer<List<ReadingRecord>>();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        readingHistoryRepositoryProvider.overrideWithValue(
          _FakeReadingHistoryRepository(() => completer.future),
        ),
      ],
    );
    addTearDown(container.dispose);

    final subscription = container.listen(readingHistoryRecordsProvider, (_, _) {});
    addTearDown(subscription.close);

    expect(
      container.read(readingHistoryRecordsProvider),
      isA<AsyncLoading<List<ReadingRecord>>>(),
    );
    completer.complete(const []);
    await container.read(readingHistoryRecordsProvider.future);
    expect(
      container.read(readingHistoryRecordsProvider),
      isA<AsyncData<List<ReadingRecord>>>(),
    );
  });

  test('records provider exposes repository errors', () async {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        readingHistoryRepositoryProvider.overrideWithValue(
          _FakeReadingHistoryRepository(() async => throw Exception('offline')),
        ),
      ],
    );
    addTearDown(container.dispose);

    await expectLater(
      container.read(readingHistoryRecordsProvider.future),
      throwsA(isA<Exception>()),
    );
    expect(
      container.read(readingHistoryRecordsProvider),
      isA<AsyncError<List<ReadingRecord>>>(),
    );
  });
}

class _FakeReadingHistoryRepository implements ReadingHistoryRepository {
  const _FakeReadingHistoryRepository(this.loadRecords);

  final Future<List<ReadingRecord>> Function() loadRecords;

  @override
  Future<List<ReadingRecord>> getReadingRecords() => loadRecords();
}
