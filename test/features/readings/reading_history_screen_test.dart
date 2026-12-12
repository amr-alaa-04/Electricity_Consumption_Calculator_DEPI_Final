import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:electricity_consumption_calculator/features/readings/domain/entities/reading_record.dart';
import 'package:electricity_consumption_calculator/features/readings/domain/repositories/reading_history_repository.dart';
import 'package:electricity_consumption_calculator/features/readings/presentation/controllers/reading_history_controller.dart';
import 'package:electricity_consumption_calculator/features/readings/presentation/reading_history_screen.dart';
import 'package:electricity_consumption_calculator/features/readings/presentation/widgets/reading_history_entry_card.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';

void main() {
  tearDown(() {
    if (Get.isRegistered<ReadingHistoryController>()) {
      Get.delete<ReadingHistoryController>(force: true);
    }
  });
  testWidgets('renders the localized history header, overview, and filters', (tester) async {
    await _pumpHistoryScreen(tester);

    expect(find.byKey(const ValueKey('reading-history-screen')), findsOneWidget);
    expect(find.text('Reading history'), findsOneWidget);
    expect(find.text('Total readings: 14'), findsOneWidget);
    expect(find.text('Updated automatically'), findsOneWidget);
    expect(find.text('All (14)'), findsOneWidget);
    expect(find.text('Main apartment meter'), findsAtLeastNWidgets(1));
    expect(find.text('Filter by date (month / year)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('displays repository entries newest first', (tester) async {
    await _pumpHistoryScreen(tester);

    final october = find.byKey(const ValueKey('reading-history-entry-reading-2023-10'));
    final september = find.byKey(const ValueKey('reading-history-entry-reading-2023-09'));
    final august = find.byKey(const ValueKey('reading-history-entry-reading-2023-08'));

    expect(find.byType(ReadingHistoryEntryCard), findsNWidgets(3));
    expect(find.text('14,892'), findsOneWidget);
    expect(find.text('14,550'), findsOneWidget);
    expect(find.text('14,255'), findsOneWidget);
    expect(find.text('485.50 EGP'), findsOneWidget);
    expect(find.text('388.20 EGP'), findsOneWidget);
    expect(find.text('540.00 EGP'), findsOneWidget);
    expect(tester.getTopLeft(october).dy, lessThan(tester.getTopLeft(september).dy));
    expect(tester.getTopLeft(september).dy, lessThan(tester.getTopLeft(august).dy));
  });

  testWidgets('All and meter filters show only available matching records', (tester) async {
    await _pumpHistoryScreen(tester);

    expect(find.byType(ReadingHistoryEntryCard), findsNWidgets(3));
    expect(find.text('Total readings: 14'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('reading-history-filter-meter')));
    await tester.pumpAndSettle();

    final meterChip = find.descendant(
      of: find.byKey(const ValueKey('reading-history-filter-meter')),
      matching: find.byType(FilterChip),
    );
    expect(tester.widget<FilterChip>(meterChip).selected, isTrue);
    expect(find.byType(ReadingHistoryEntryCard), findsNWidgets(3));
    expect(find.text('Total readings: 14'), findsOneWidget);
  });

  testWidgets('filters can be selected and customization opens options', (tester) async {
    await _pumpHistoryScreen(tester);

    await tester.tap(find.byKey(const ValueKey('reading-history-filter-meter')));
    await tester.pumpAndSettle();
    final meterChip = find.descendant(
      of: find.byKey(const ValueKey('reading-history-filter-meter')),
      matching: find.byType(FilterChip),
    );
    expect(tester.widget<FilterChip>(meterChip).selected, isTrue);

    final periodFilter = find.byKey(const ValueKey('reading-history-filter-period'));
    await tester.ensureVisible(periodFilter);
    await tester.pumpAndSettle();
    await tester.tap(periodFilter);
    await tester.pumpAndSettle();
    expect(find.text('Select billing period'), findsOneWidget);
    await tester.tap(find.text('10/2023'));
    await tester.pumpAndSettle();
    final periodChip = find.descendant(
      of: find.byKey(const ValueKey('reading-history-filter-period')),
      matching: find.byType(FilterChip),
    );
    expect(tester.widget<FilterChip>(periodChip).selected, isTrue);
    expect(find.byType(ReadingHistoryEntryCard), findsOneWidget);
    expect(
      find.byKey(const ValueKey('reading-history-entry-reading-2023-10')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('reading-history-entry-reading-2023-09')),
      findsNothing,
    );

    final allFilter = find.byKey(const ValueKey('reading-history-filter-all'));
    await tester.ensureVisible(allFilter);
    await tester.pumpAndSettle();
    await tester.tap(allFilter);
    await tester.pumpAndSettle();
    final allChip = find.descendant(
      of: find.byKey(const ValueKey('reading-history-filter-all')),
      matching: find.byType(FilterChip),
    );
    expect(tester.widget<FilterChip>(allChip).selected, isTrue);
    expect(find.byType(ReadingHistoryEntryCard), findsNWidgets(3));

    final customizeButton = find.byKey(
      const ValueKey('reading-history-customize'),
    );
    await tester.ensureVisible(customizeButton);
    await tester.tap(customizeButton);
    await tester.pumpAndSettle();
    expect(find.text('Customize history filters'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.byType(ReadingHistoryEntryCard), findsNWidgets(3));
    expect(tester.widget<FilterChip>(allChip).selected, isTrue);
  });

  testWidgets('shows empty state and allows resetting unmatched meter filter', (
    tester,
  ) async {
    final repository = _FakeReadingHistoryRepository(
      () async => [_readingRecord(meterId: 'another-meter')],
    );
    await _pumpHistoryScreen(tester, repository: repository);

    await tester.tap(find.byKey(const ValueKey('reading-history-filter-meter')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('reading-history-empty-state')), findsOneWidget);
    expect(find.text('No readings match the selected filters.'), findsOneWidget);
    expect(find.byType(ReadingHistoryEntryCard), findsNothing);
    expect(find.text('Total readings: 14'), findsOneWidget);

    final resetButton = find.byKey(const ValueKey('reading-history-empty-reset'));
    await tester.ensureVisible(resetButton);
    await tester.tap(resetButton);
    await tester.pumpAndSettle();

    final allChip = find.descendant(
      of: find.byKey(const ValueKey('reading-history-filter-all')),
      matching: find.byType(FilterChip),
    );
    expect(tester.widget<FilterChip>(allChip).selected, isTrue);
    expect(find.byType(ReadingHistoryEntryCard), findsOneWidget);
  });

  testWidgets('edit shows feedback and delete removes the record', (tester) async {
    await _pumpHistoryScreen(tester);

    final editButton = find.byKey(const ValueKey('reading-history-edit')).first;
    await tester.ensureVisible(editButton);
    await tester.tap(editButton);
    await tester.pumpAndSettle();
    expect(find.text('Editing readings is not available in this phase.'), findsOneWidget);

    expect(find.byType(ReadingHistoryEntryCard), findsNWidgets(3));
    final deleteButton = find.byKey(const ValueKey('reading-history-delete')).first;
    await tester.ensureVisible(deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    expect(find.byType(ReadingHistoryEntryCard), findsNWidgets(2));
  });

  testWidgets('shows loading and error states from the repository provider', (tester) async {
    final completer = Completer<List<ReadingRecord>>();
    final repository = _FakeReadingHistoryRepository(() => completer.future);
    await _pumpHistoryScreen(tester, repository: repository, settle: false);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    completer.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    expect(find.text('Unable to load reading history.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('supports Arabic RTL and a narrow viewport without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpHistoryScreen(
      tester,
      locale: const Locale('ar', 'EG'),
      useTallViewport: false,
    );

    expect(find.text('سجل القراءات'), findsOneWidget);
    expect(find.text('إجمالي القراءات المسجلة: 14 قراءة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpHistoryScreen(
  WidgetTester tester, {
  Locale locale = const Locale('en', 'US'),
  ReadingHistoryRepository? repository,
  bool settle = true,
  bool useTallViewport = true,
}) async {
  if (useTallViewport) {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  if (Get.isRegistered<ReadingHistoryController>()) {
    Get.delete<ReadingHistoryController>(force: true);
  }
  ReadingHistoryBinding(repository: repository).dependencies();

  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ReadingHistoryScreen(),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

class _FakeReadingHistoryRepository implements ReadingHistoryRepository {
  const _FakeReadingHistoryRepository(this.loadRecords);

  final Future<List<ReadingRecord>> Function() loadRecords;

  @override
  Future<List<ReadingRecord>> getReadingRecords() => loadRecords();
}

ReadingRecord _readingRecord({required String meterId}) => ReadingRecord(
  id: 'test-reading',
  meterId: meterId,
  currentReading: 1200,
  readingDate: DateTime(2023, 10, 15),
  billingCycle: '10/2023',
  previousReading: 1100,
  previousReadingDate: DateTime(2023, 9, 15),
  consumptionDifference: 100,
  estimatedBillCostEgp: 150,
  tariffTier: 2,
  inputMethod: ReadingInputMethod.manual,
);
