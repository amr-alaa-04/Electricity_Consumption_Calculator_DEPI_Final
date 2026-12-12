import 'dart:async';

import 'package:electricity_consumption_calculator/features/appliances/domain/entities/appliance_dashboard_data.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/entities/appliance_management_summary.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/repositories/appliance_repository.dart';
import 'package:electricity_consumption_calculator/features/appliances/presentation/appliances_management_screen.dart';
import 'package:electricity_consumption_calculator/features/appliances/presentation/controllers/appliances_controller.dart';
import 'package:electricity_consumption_calculator/features/appliances/data/datasources/appliance_demo_data_source.dart';
import 'package:electricity_consumption_calculator/core/widgets/navigation/app_bottom_navigation_bar.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  final demoDataSource = const ApplianceDemoDataSource();

  tearDown(Get.reset);

  testWidgets('renders reference summary, filters, and all appliance cards', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 2400);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        data: await demoDataSource.getDashboardData(),
        locale: const Locale('en', 'US'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('appliances-management-screen')), findsOneWidget);
    expect(find.text('5 registered and active appliances'), findsOneWidget);
    expect(find.text('Consumption efficiency 84%'), findsOneWidget);
    expect(find.text('342'), findsOneWidget);
    expect(find.text('485.50'), findsOneWidget);
    expect(find.textContaining('Living room air conditioner (42%)'), findsOneWidget);
    expect(find.byKey(const ValueKey('appliances-category-filter-scroll')), findsOneWidget);
    expect(find.byKey(const ValueKey('appliance-card-appliance-living-room-ac')), findsOneWidget);
    expect(find.byKey(const ValueKey('appliance-card-appliance-refrigerator')), findsOneWidget);
    expect(find.byKey(const ValueKey('appliance-card-appliance-water-heater')), findsOneWidget);
    expect(find.byKey(const ValueKey('appliance-card-appliance-washing-machine')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('appliance-card-appliance-lighting-smart-tvs')),
      findsOneWidget,
    );
    expect(find.text('High consumption in winter'), findsNWidgets(2));
    expect(find.byKey(const ValueKey('appliances-add-cta')), findsOneWidget);

    final navigation = tester.widget<AppBottomNavigationBar>(
      find.byType(AppBottomNavigationBar),
    );
    expect(navigation.currentIndex, 2);
  });

  testWidgets('shows the loading state', (tester) async {
    final pending = Completer<ApplianceDashboardData>();
    await tester.pumpWidget(_app(future: pending.future));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows an error state and retry action', (tester) async {
    await tester.pumpWidget(_app(error: true));
    await tester.pumpAndSettle();
    expect(find.text('Could not load appliances. Please try again later.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('shows an empty state when there are no appliance records', (
    tester,
  ) async {
    await tester.pumpWidget(_app(data: _emptyDashboard()));
    await tester.pumpAndSettle();
    expect(find.text('No appliances registered'), findsOneWidget);
  });

  testWidgets('supports a narrow Arabic RTL layout without overflow', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        data: await demoDataSource.getDashboardData(),
        locale: const Locale('ar', 'EG'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.byKey(const ValueKey('appliances-management-screen')))),
      TextDirection.rtl,
    );
    expect(find.text('إدارة الأجهزة الكهربائية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _app({
  ApplianceDashboardData? data,
  Future<ApplianceDashboardData>? future,
  bool error = false,
  Locale locale = const Locale('en', 'US'),
}) {
  if (Get.isRegistered<AppliancesController>()) {
    Get.delete<AppliancesController>(force: true);
  }
  AppliancesBinding(
    repository: _FakeApplianceRepository(() {
      if (error) return Future<ApplianceDashboardData>.error(Exception('load failed'));
      return data != null ? Future<ApplianceDashboardData>.value(data) : future!;
    }),
  ).dependencies();
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const AppliancesManagementScreen(),
    ),
  );
}

class _FakeApplianceRepository implements ApplianceRepository {
  const _FakeApplianceRepository(this._loader);

  final Future<ApplianceDashboardData> Function() _loader;

  @override
  Future<ApplianceDashboardData> getDashboardData() => _loader();
}

ApplianceDashboardData _emptyDashboard() => ApplianceDashboardData(
  appliances: const [],
  summary: const ApplianceManagementSummary(
    activeApplianceCount: 0,
    efficiencyPercent: 0,
    totalMonthlyConsumptionKwh: 0,
    estimatedMonthlyCostEgp: 0,
    tariffTierNumber: 4,
    largestConsumerApplianceId: 'none',
    largestConsumerSharePercent: 0,
  ),
);
