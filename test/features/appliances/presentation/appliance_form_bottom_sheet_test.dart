import 'package:electricity_consumption_calculator/core/widgets/inputs/app_dropdown_field.dart';
import 'package:electricity_consumption_calculator/core/widgets/inputs/app_number_field.dart';
import 'package:electricity_consumption_calculator/core/widgets/inputs/app_text_field.dart';
import 'package:electricity_consumption_calculator/features/appliances/data/datasources/appliance_demo_data_source.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/entities/appliance.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/entities/appliance_category.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/entities/appliance_dashboard_data.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/entities/appliance_form_draft.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/repositories/appliance_repository.dart';
import 'package:electricity_consumption_calculator/features/appliances/presentation/appliances_management_screen.dart';
import 'package:electricity_consumption_calculator/features/appliances/presentation/controllers/appliances_controller.dart';
import 'package:electricity_consumption_calculator/features/appliances/presentation/widgets/appliance_form_bottom_sheet.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  late ApplianceDashboardData dashboardData;

  setUp(() async {
    Get.reset();
    dashboardData = await const ApplianceDemoDataSource().getDashboardData();
  });

  tearDown(Get.reset);

  testWidgets('header Add opens an empty form', (tester) async {
    await tester.pumpWidget(_screenApp(dashboardData));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('appliances-header-add')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('appliance-form-title')), findsOneWidget);
    expect(_textController(tester, 'appliance-form-name').text, isEmpty);
    expect(_numberController(tester, 'appliance-form-power').text, isEmpty);
    expect(
      tester
          .widget<AppDropdownField<ApplianceCategory>>(
            find.byKey(const ValueKey('appliance-form-category')),
          )
          .value,
      isNull,
    );
  });

  testWidgets('bottom Add opens the same empty form', (tester) async {
    _useTallViewport(tester);
    await tester.pumpWidget(_screenApp(dashboardData));
    await tester.pumpAndSettle();

    final addButton = find.byKey(const ValueKey('appliances-add-cta'));
    await tester.scrollUntilVisible(
      addButton,
      300,
      scrollable: find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('appliance-form-title')), findsOneWidget);
    expect(_textController(tester, 'appliance-form-name').text, isEmpty);
  });

  testWidgets('Edit opens a prefilled form and preserves the appliance ID', (
    tester,
  ) async {
    _useTallViewport(tester);
    final appliance = dashboardData.appliances.first;
    await tester.pumpWidget(
      _sheetHarness(
        appliance: appliance,
        onResult: (draft) => _lastDraft = draft,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open-appliance-form')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('appliance-form-title')), findsOneWidget);
    expect(_textController(tester, 'appliance-form-name').text, 'Living-room AC');
    expect(_numberController(tester, 'appliance-form-power').text, '1500');
    expect(_numberController(tester, 'appliance-form-hours').text, '8');
    expect(_numberController(tester, 'appliance-form-days').text, '30');
    expect(
      tester
          .widget<AppDropdownField<ApplianceCategory>>(
            find.byKey(const ValueKey('appliance-form-category')),
          )
          .value,
      ApplianceCategory.cooling,
    );

    final saveButton = find.byKey(const ValueKey('appliance-form-save'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(_lastDraft?.id, 'appliance-living-room-ac');
  });

  testWidgets('required appliance name is validated and sheet remains open', (
    tester,
  ) async {
    _useTallViewport(tester);
    await _openForm(tester);
    final saveButton = find.byKey(const ValueKey('appliance-form-save'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('This field is required.'), findsNWidgets(5));
    expect(find.byKey(const ValueKey('appliance-form-sheet')), findsOneWidget);
  });

  testWidgets('power accepts inclusive 1 and 10000 W boundaries', (tester) async {
    for (final value in ['1', '10000']) {
      await _openForm(tester);
      await _fillForm(tester, power: value);
      await tester.tap(find.byKey(const ValueKey('appliance-form-save')));
      await tester.pumpAndSettle();
      expect(_lastDraft?.powerWatts, double.parse(value));
    }
  });

  testWidgets('power rejects values outside 1 to 10000 W', (tester) async {
    for (final value in ['0', '10001']) {
      await _openForm(tester);
      await _fillForm(tester, power: value);
      await tester.tap(find.byKey(const ValueKey('appliance-form-save')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a value from 1 to 10,000 W.'), findsOneWidget);
      expect(find.byKey(const ValueKey('appliance-form-sheet')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('appliance-form-cancel')));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('hours accepts 0 and 24, and rejects values outside the range', (
    tester,
  ) async {
    for (final value in ['0', '24']) {
      await _openForm(tester);
      await _fillForm(tester, hours: value);
      await tester.tap(find.byKey(const ValueKey('appliance-form-save')));
      await tester.pumpAndSettle();
      expect(_lastDraft?.operatingHoursPerDay, double.parse(value));
    }

    for (final value in ['24.1']) {
      await _openForm(tester);
      await _fillForm(tester, hours: value);
      await tester.tap(find.byKey(const ValueKey('appliance-form-save')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a value from 0 to 24 hours.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('appliance-form-cancel')));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('days accepts 1 and 31, and rejects out-of-range and fractional days', (
    tester,
  ) async {
    for (final value in ['1', '31']) {
      await _openForm(tester);
      await _fillForm(tester, days: value);
      await tester.tap(find.byKey(const ValueKey('appliance-form-save')));
      await tester.pumpAndSettle();
      expect(_lastDraft?.operatingDaysPerMonth, int.parse(value));
    }

    for (final value in ['0', '32', '2.5']) {
      await _openForm(tester);
      await _fillForm(tester, days: value);
      await tester.tap(find.byKey(const ValueKey('appliance-form-save')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a whole number from 1 to 31 days.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('appliance-form-cancel')));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Arabic and Persian digits normalize when creating a typed draft', (
    tester,
  ) async {
    _useTallViewport(tester);
    ApplianceFormDraft? result;
    await tester.pumpWidget(_sheetHarness(onResult: (draft) => result = draft));
    await tester.tap(find.byKey(const ValueKey('open-appliance-form')));
    await tester.pumpAndSettle();

    await _fillForm(tester, power: '١٥٠٠', hours: '۴٫٥', days: '٣٠');
    final saveButton = find.byKey(const ValueKey('appliance-form-save'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(result, isA<ApplianceFormDraft>());
    expect(result!.powerWatts, 1500);
    expect(result!.operatingHoursPerDay, 4.5);
    expect(result!.operatingDaysPerMonth, 30);
    expect(result!.category, ApplianceCategory.cooling);
  });

  testWidgets('cancel closes the sheet and returns no draft', (tester) async {
    _useTallViewport(tester);
    ApplianceFormDraft? result;
    var returned = false;
    await tester.pumpWidget(
      _sheetHarness(
        onResult: (draft) {
          returned = true;
          result = draft;
        },
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open-appliance-form')));
    await tester.pumpAndSettle();
    final cancelButton = find.byKey(const ValueKey('appliance-form-cancel'));
    await tester.ensureVisible(cancelButton);
    await tester.tap(cancelButton);
    await tester.pumpAndSettle();

    expect(returned, isTrue);
    expect(result, isNull);
  });

  testWidgets('valid Save returns draft and screen shows saved feedback', (
    tester,
  ) async {
    _useTallViewport(tester);
    await tester.pumpWidget(_screenApp(dashboardData));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('appliances-header-add')));
    await tester.pumpAndSettle();

    await _fillForm(tester);
    final saveButton = find.byKey(const ValueKey('appliance-form-save'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Appliance saved'), findsOneWidget);
  });

  testWidgets('Arabic RTL sheet remains scrollable and safe with keyboard inset', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    await tester.pumpWidget(_sheetHarness(locale: const Locale('ar', 'EG')));
    await tester.tap(find.byKey(const ValueKey('open-appliance-form')));
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.byKey(const ValueKey('appliance-form-sheet')))),
      TextDirection.rtl,
    );
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

ApplianceFormDraft? _lastDraft;

void _useTallViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 1400);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _openForm(WidgetTester tester) async {
  _useTallViewport(tester);
  _lastDraft = null;
  await tester.pumpWidget(_sheetHarness(onResult: (draft) => _lastDraft = draft));
  await tester.tap(find.byKey(const ValueKey('open-appliance-form')));
  await tester.pumpAndSettle();
}

Future<void> _fillForm(
  WidgetTester tester, {
  String name = 'Desk fan',
  String power = '80',
  String hours = '4',
  String days = '30',
}) async {
  await tester.enterText(_fieldInput('appliance-form-name'), name);
  await tester.enterText(_numberInput('appliance-form-power'), power);
  await tester.enterText(_numberInput('appliance-form-hours'), hours);
  await tester.enterText(_numberInput('appliance-form-days'), days);
  final categoryField = find.byKey(const ValueKey('appliance-form-category'));
  await tester.ensureVisible(categoryField);
  await tester.tap(categoryField);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Cooling').last);
  await tester.pumpAndSettle();
}

Finder _fieldInput(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(TextFormField),
);

Finder _numberInput(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(TextFormField),
);

TextEditingController _textController(WidgetTester tester, String key) =>
    tester.widget<AppTextField>(find.byKey(ValueKey(key))).controller!;

TextEditingController _numberController(WidgetTester tester, String key) =>
    tester.widget<AppNumberField>(find.byKey(ValueKey(key))).controller!;

Widget _screenApp(ApplianceDashboardData data) {
  if (Get.isRegistered<AppliancesController>()) {
    Get.delete<AppliancesController>(force: true);
  }
  AppliancesBinding(repository: _StaticApplianceRepository(data)).dependencies();
  return const ProviderScope(
    child: MaterialApp(
      locale: Locale('en', 'US'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: AppliancesManagementScreen(),
    ),
  );
}

class _StaticApplianceRepository implements ApplianceRepository {
  const _StaticApplianceRepository(this._data);

  final ApplianceDashboardData _data;

  @override
  Future<ApplianceDashboardData> getDashboardData() async => _data;
}

Widget _sheetHarness({
  ValueChanged<ApplianceFormDraft?>? onResult,
  Locale locale = const Locale('en', 'US'),
  Appliance? appliance,
}) => MaterialApp(
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(
    body: _SheetHarnessBody(onResult: onResult, appliance: appliance),
  ),
);

class _SheetHarnessBody extends StatelessWidget {
  const _SheetHarnessBody({this.onResult, this.appliance});

  final ValueChanged<ApplianceFormDraft?>? onResult;
  final Appliance? appliance;

  @override
  Widget build(BuildContext context) => Center(
    child: FilledButton(
      key: const ValueKey('open-appliance-form'),
      onPressed: () async {
        final result = await ApplianceFormBottomSheet.show(
          context,
          appliance: appliance,
        );
        onResult?.call(result);
      },
      child: const Text('Open'),
    ),
  );
}
