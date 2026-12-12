import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:electricity_consumption_calculator/core/theme/app_colors.dart';
import 'package:electricity_consumption_calculator/core/widgets/navigation/app_bottom_navigation_bar.dart';
import 'package:electricity_consumption_calculator/features/bill_breakdown/data/bill_breakdown_demo_data.dart';
import 'package:electricity_consumption_calculator/features/bill_breakdown/presentation/bill_breakdown_screen.dart';
import 'package:electricity_consumption_calculator/features/analytics/analytics_providers.dart';
import 'package:electricity_consumption_calculator/features/analytics/domain/entities/analytics_dashboard_data.dart';
import 'package:electricity_consumption_calculator/features/analytics/domain/entities/appliance_consumption.dart';
import 'package:electricity_consumption_calculator/features/analytics/domain/repositories/analytics_repository.dart';
import 'package:electricity_consumption_calculator/features/analytics/presentation/analytics_screen.dart';
import 'package:electricity_consumption_calculator/features/analytics/presentation/controllers/analytics_controller.dart';
import 'package:electricity_consumption_calculator/features/analytics/presentation/widgets/analytics_appliance_distribution.dart';
import 'package:electricity_consumption_calculator/features/analytics/presentation/widgets/analytics_appliance_list.dart';
import 'package:electricity_consumption_calculator/features/analytics/presentation/widgets/analytics_consumption_chart.dart';
import 'package:electricity_consumption_calculator/features/analytics/presentation/widgets/analytics_savings_teaser.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('renders provider summary values and bottom navigation', (
    tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const Locale('en', 'US')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('analytics-screen')), findsOneWidget);
    expect(find.text('October 2023'), findsOneWidget);
    expect(find.text('Tier 4'), findsOneWidget);
    expect(find.textContaining('446.55'), findsOneWidget);
    expect(find.text('11.4'), findsOneWidget);
    expect(find.text('16.2'), findsOneWidget);
    expect(find.text('84'), findsOneWidget);
    expect(find.text('Very Good'), findsOneWidget);

    final navigation = tester.widget<AppBottomNavigationBar>(
      find.byType(AppBottomNavigationBar),
    );
    expect(navigation.currentIndex, 0);
  });

  testWidgets('month selector opens the single available demo period', (
    tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const Locale('en', 'US')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('October 2023'));
    await tester.pumpAndSettle();

    expect(find.text('October 2023'), findsNWidgets(2));
  });

  testWidgets('shows provider loading and error states', (tester) async {
    final completer = Completer<AnalyticsDashboardData>();
    Get.reset();
    AnalyticsBinding(
      repository: _FakeAnalyticsRepository(() => completer.future),
    ).dependencies();
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('en', 'US'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AnalyticsScreen(),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.completeError(StateError('sample failure'));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('analytics-screen'))),
    )!;
    expect(find.text(l10n.analyticsLoadError), findsOneWidget);
    expect(find.text(l10n.retry), findsOneWidget);
  });

  testWidgets('Arabic RTL summary fits a narrow viewport without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_localizedApp(const Locale('ar', 'EG')));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('analytics-screen'))),
    )!;
    expect(
      Directionality.of(
        tester.element(find.byKey(const ValueKey('analytics-screen'))),
      ),
      TextDirection.rtl,
    );
    expect(find.text(l10n.analyticsTitle), findsOneWidget);
    expect(find.byType(AppBottomNavigationBar), findsOneWidget);
    expect(
      tester.takeException(),
      isNull,
    );
  });

  testWidgets('daily chart renders all seven values and highlights Monday', (
    tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const Locale('en', 'US')));
    await tester.pumpAndSettle();

    final chart = find.byType(AnalyticsConsumptionChart);
    expect(chart, findsOneWidget);
    const expectedValues = {
      'saturday': '10.2',
      'sunday': '11.8',
      'monday': '16.8',
      'tuesday': '12.5',
      'wednesday': '9.7',
      'thursday': '13.1',
      'friday': '8.4',
    };
    for (final entry in expectedValues.entries) {
      final weekday = entry.key;
      expect(find.byKey(ValueKey('analytics-consumption-value-$weekday')), findsOneWidget);
      expect(
        tester
            .widget<Text>(
              find.byKey(ValueKey('analytics-consumption-value-$weekday')),
            )
            .data,
        entry.value,
      );
      expect(find.byKey(ValueKey('analytics-chart-bar-$weekday')), findsOneWidget);
    }
    expect(find.text('16.8'), findsOneWidget);

    final mondayBar = tester.widget<Container>(
      find.byKey(const ValueKey('analytics-chart-bar-monday')),
    );
    expect(
      (mondayBar.decoration! as BoxDecoration).color,
      AppColors.primaryContainer,
    );
  });

  testWidgets('Daily is selected and unavailable chart periods are disabled', (
    tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const Locale('en', 'US')));
    await tester.pumpAndSettle();

    final semantics = tester.ensureSemantics();
    final daily = tester.getSemantics(
      find.byKey(const ValueKey('analytics-period-daily')),
    );
    final monthly = tester.getSemantics(
      find.byKey(const ValueKey('analytics-period-monthly')),
    );
    final compare = tester.getSemantics(
      find.byKey(const ValueKey('analytics-period-compare')),
    );
    expect(daily.getSemanticsData().flagsCollection.isSelected, Tristate.isTrue);
    expect(daily.getSemanticsData().flagsCollection.isEnabled, Tristate.isFalse);
    expect(monthly.getSemanticsData().flagsCollection.isEnabled, Tristate.isFalse);
    expect(compare.getSemanticsData().flagsCollection.isEnabled, Tristate.isFalse);
    expect(find.byType(AnalyticsConsumptionChart), findsOneWidget);
    expect(find.text('June'), findsNothing);
    expect(find.text('January'), findsNothing);
    semantics.dispose();
  });

  testWidgets('chart fits a narrow Arabic RTL viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_localizedApp(const Locale('ar', 'EG')));
    await tester.pumpAndSettle();

    expect(find.byType(AnalyticsConsumptionChart), findsOneWidget);
    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('analytics-screen'))),
    )!;
    expect(find.text(l10n.analyticsWeekdayMonday), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('appliance distribution renders its total, categories and shares', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final data = await container.read(analyticsDashboardDataProvider.future);

    await tester.pumpWidget(
      _localizedWidget(
        const Locale('en', 'US'),
        (context) => Scaffold(
          body: SingleChildScrollView(
            child: AnalyticsApplianceDistribution(
              l10n: AppLocalizations.of(context)!,
              breakdown: data.applianceBreakdown,
            ),
          ),
        ),
      ),
    );

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AnalyticsApplianceDistribution)),
    )!;
    expect(find.byKey(const ValueKey('analytics-appliance-donut')), findsOneWidget);
    expect(find.text('342'), findsOneWidget);
    expect(find.text(l10n.analyticsMonthlyKwhUnit), findsOneWidget);
    expect(find.text(l10n.analyticsActiveDevicesTemplate(5)), findsOneWidget);
    for (final (type, percentage) in [
      ('Living room AC', '42%'),
      ('Refrigerator', '26%'),
      ('Water heater', '14%'),
      ('Washing machine', '10%'),
      ('Lighting and TV', '8%'),
    ]) {
      expect(find.text(type), findsOneWidget);
      expect(find.text(percentage), findsOneWidget);
    }
  });

  testWidgets('appliance list renders all provider consumption and cost values', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final data = await container.read(analyticsDashboardDataProvider.future);

    await tester.pumpWidget(
      _localizedWidget(
        const Locale('en', 'US'),
        (context) => Scaffold(
          body: SingleChildScrollView(
            child: AnalyticsApplianceList(
              l10n: AppLocalizations.of(context)!,
              appliances: data.applianceBreakdown.appliances,
            ),
          ),
        ),
      ),
    );

    expect(find.byType(AnalyticsApplianceList), findsOneWidget);
    expect(
      find.byKey(const ValueKey('analytics-appliance-row-livingRoomAirConditioner')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('analytics-appliance-row-refrigerator')), findsOneWidget);
    expect(find.byKey(const ValueKey('analytics-appliance-row-waterHeater')), findsOneWidget);
    expect(find.byKey(const ValueKey('analytics-appliance-row-washingMachine')), findsOneWidget);
    expect(find.byKey(const ValueKey('analytics-appliance-row-lightingAndTv')), findsOneWidget);

    for (final value in [
      '143.6',
      '88.9',
      '47.8',
      '34.2',
      '27.5',
      '203.90',
      '126.20',
      '67.90',
      '48.55',
      '38.95',
    ]) {
      expect(find.textContaining(value), findsOneWidget);
    }
  });

  testWidgets('appliance list safely omits missing specifications in Arabic RTL', (
    tester,
  ) async {
    const appliance = ApplianceConsumption(
      type: AnalyticsApplianceType.refrigerator,
      name: 'Refrigerator',
      monthlyConsumptionKwh: 88.9,
      estimatedCostEgp: 126.2,
      sharePercent: 26,
    );

    await tester.pumpWidget(
      _localizedWidget(
        const Locale('ar', 'EG'),
        (context) => Scaffold(
          body: SingleChildScrollView(
            child: AnalyticsApplianceList(
              l10n: AppLocalizations.of(context)!,
              appliances: const [appliance],
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('88.9'), findsOneWidget);
    expect(find.textContaining('126.20'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Analytics appliance sections fit a narrow Arabic RTL screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_localizedApp(const Locale('ar', 'EG')));
    await tester.pumpAndSettle();

    expect(find.byType(AnalyticsApplianceDistribution), findsOneWidget);
    expect(find.byType(AnalyticsApplianceList), findsOneWidget);
    expect(find.byType(AnalyticsSavingsTeaser), findsOneWidget);
    expect(find.byKey(const ValueKey('analytics-appliance-donut')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('savings teaser renders the provider suggestion and CTA', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final data = await container.read(analyticsDashboardDataProvider.future);

    await tester.pumpWidget(
      _localizedWidget(
        const Locale('en', 'US'),
        (context) => Scaffold(
          body: AnalyticsSavingsTeaser(
            l10n: AppLocalizations.of(context)!,
            data: data.savingsSimulatorTeaser,
            onTrySimulatorPressed: () {},
          ),
        ),
      ),
    );

    expect(find.textContaining('2 hours daily'), findsOneWidget);
    expect(find.textContaining('95 EGP'), findsOneWidget);
    expect(find.text('Try simulator now'), findsOneWidget);
  });

  testWidgets('teaser CTA opens the existing Bill Breakdown screen', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/analytics-preview',
      routes: [
        GoRoute(
          path: '/analytics-preview',
          builder: (_, _) => const AnalyticsScreen(),
        ),
        GoRoute(
          path: '/bill-breakdown',
          builder: (_, _) => BillBreakdownScreen(
            summary: BillBreakdownDemoData.summary,
            savingInsight: BillBreakdownDemoData.savings,
            tariffTiers: BillBreakdownDemoData.tariffTiers,
            fees: BillBreakdownDemoData.fees,
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          locale: const Locale('en', 'US'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AnalyticsConsumptionChart), findsOneWidget);
    expect(find.byType(AnalyticsApplianceDistribution), findsOneWidget);
    expect(find.byType(AnalyticsApplianceList), findsOneWidget);
    expect(find.byType(AnalyticsSavingsTeaser), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('analytics-savings-teaser-cta')),
    );
    await tester.tap(find.byKey(const ValueKey('analytics-savings-teaser-cta')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('bill-breakdown-screen')), findsOneWidget);
    expect(
      GoRouterState.of(
        tester.element(find.byKey(const ValueKey('bill-breakdown-screen'))),
      ).uri.path,
      '/bill-breakdown',
    );
  });
}

class _FakeAnalyticsRepository implements AnalyticsRepository {
  const _FakeAnalyticsRepository(this._loader);

  final Future<AnalyticsDashboardData> Function() _loader;

  @override
  Future<AnalyticsDashboardData> getDashboardData() => _loader();
}

Widget _localizedApp(Locale locale) => ProviderScope(
  child: MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const AnalyticsScreen(),
  ),
);

Widget _localizedWidget(Locale locale, WidgetBuilder builder) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Builder(builder: builder),
);
