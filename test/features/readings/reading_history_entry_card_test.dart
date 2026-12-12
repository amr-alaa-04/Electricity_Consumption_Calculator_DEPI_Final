import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:electricity_consumption_calculator/features/readings/data/datasources/reading_history_demo_data_source.dart';
import 'package:electricity_consumption_calculator/features/readings/domain/entities/reading_record.dart';
import 'package:electricity_consumption_calculator/features/readings/presentation/widgets/reading_history_entry_card.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';

void main() {
  late List<ReadingRecord> records;

  setUp(() async {
    records = await const ReadingHistoryDemoDataSource().getReadingRecords();
  });

  testWidgets('renders the reading metrics and input method', (tester) async {
    await _pumpEntryCard(tester, records.first, isLatest: true);

    expect(find.text('14,892'), findsOneWidget);
    expect(find.text('+342'), findsOneWidget);
    expect(find.text('485.50 EGP'), findsOneWidget);
    expect(find.text('Smart scan (OCR)'), findsOneWidget);
    expect(find.text('Latest'), findsOneWidget);
  });

  testWidgets('details expand and collapse for the selected record', (tester) async {
    await _pumpEntryCard(tester, records.first, isLatest: true);

    expect(find.text('11.4 kWh / day'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('reading-history-details')));
    await tester.pumpAndSettle();
    expect(find.text('Previous reference reading:'), findsOneWidget);
    expect(find.text('11.4 kWh / day'), findsOneWidget);
    expect(find.text('Sanitation and customer service fees:'), findsOneWidget);
    expect(find.text('18.50 EGP'), findsOneWidget);
    expect(find.text('99.2% image verified'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('reading-history-details')));
    await tester.pumpAndSettle();
    expect(find.text('11.4 kWh / day'), findsNothing);
  });

  testWidgets('omits null optional details and renders the available comparison', (
    tester,
  ) async {
    await _pumpEntryCard(tester, records[1]);

    await tester.tap(find.byKey(const ValueKey('reading-history-details')));
    await tester.pumpAndSettle();

    expect(find.text('9.5 kWh / day'), findsOneWidget);
    expect(find.text('Consumption decreased by 22.3%'), findsOneWidget);
    expect(find.textContaining('Fees:'), findsNothing);
    expect(find.textContaining('confidence'), findsNothing);
    expect(find.textContaining('Summer peak note'), findsNothing);
  });

  testWidgets('renders the voice reading note when present', (tester) async {
    await _pumpEntryCard(tester, records.last);

    await tester.tap(find.byKey(const ValueKey('reading-history-details')));
    await tester.pumpAndSettle();

    expect(find.text('Summer peak note:'), findsOneWidget);
    expect(find.text('تشغيل مستمر لمكيفات الهواء'), findsOneWidget);
  });
}

Future<void> _pumpEntryCard(
  WidgetTester tester,
  ReadingRecord record, {
  bool isLatest = false,
}) async {
  var expanded = false;
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en', 'US'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: StatefulBuilder(
              builder: (context, setState) => ReadingHistoryEntryCard(
                record: record,
                l10n: AppLocalizations.of(context)!,
                isLatest: isLatest,
                detailsExpanded: expanded,
                onToggleDetails: () => setState(() => expanded = !expanded),
                onEditPressed: () {},
                onDeletePressed: () {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
