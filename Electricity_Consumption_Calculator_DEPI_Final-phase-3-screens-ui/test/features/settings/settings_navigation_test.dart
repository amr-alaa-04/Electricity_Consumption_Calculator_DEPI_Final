import 'package:electricity_consumption_calculator/core/widgets/navigation/app_bottom_navigation_bar.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';
import 'package:electricity_consumption_calculator/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('/settings opens Settings with the Settings tab selected', (
    tester,
  ) async {
    final router = await _launchAt(tester, '/settings');

    expect(find.byKey(const ValueKey('settings-screen')), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/settings');
    expect(_selectedIndex(tester), 4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings tariff preference opens tariff management', (tester) async {
    final router = await _launchAt(tester, '/settings');
    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('settings-screen'))),
    )!;

    await tester.tap(find.text(l10n.settingsTariffTitle));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('tariff-management-screen')), findsOneWidget);
    expect(router.canPop(), isTrue);
    expect(_selectedIndex(tester), 4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tariff management Back returns to the Settings entry screen', (
    tester,
  ) async {
    await _launchAt(tester, '/settings');
    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('settings-screen'))),
    )!;
    await tester.tap(find.text(l10n.settingsTariffTitle));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('tariff-management-back')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('settings-screen')), findsOneWidget);
  });

  testWidgets('directly opened tariff management uses its Settings fallback', (
    tester,
  ) async {
    await _launchAt(tester, '/tariff-management');

    await tester.tap(find.byKey(const ValueKey('tariff-management-back')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('settings-screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home budget card Back returns to Home and system Back pops it', (
    tester,
  ) async {
    final router = await _launchAt(tester, '/main-home');
    await tester.tap(find.byKey(const ValueKey('home-budget-card')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('budget-management-screen')), findsOneWidget);
    expect(router.canPop(), isTrue);
    expect(find.byKey(const ValueKey('budget-management-back')), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('main-home-screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home reading action opens Readings and Back returns to Home', (
    tester,
  ) async {
    await _launchAt(tester, '/main-home');
    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('main-home-screen'))),
    )!;
    final action = find.text(l10n.homeActionRecordReading);
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    await tester.tap(action);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byKey(const ValueKey('readings-screen')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('readings-header-back')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('main-home-screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings tab opens /settings from every screen with bottom nav', (
    tester,
  ) async {
    final router = await _launchAt(tester, '/main-home');
    const sourceRoutes = [
      '/main-home',
      '/readings',
      '/reading-history',
      '/analytics',
      '/appliances',
      '/bill-breakdown',
    ];

    for (final sourceRoute in sourceRoutes) {
      router.go(sourceRoute);
      if (sourceRoute == '/readings') {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
      } else {
        await tester.pumpAndSettle();
      }

      await tester.tap(find.text('Settings').last);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('settings-screen')), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, '/settings');
      expect(_selectedIndex(tester), 4);
    }
    expect(tester.takeException(), isNull);
  });
}

int _selectedIndex(WidgetTester tester) =>
    tester.widget<AppBottomNavigationBar>(find.byType(AppBottomNavigationBar)).currentIndex;

Future<GoRouter> _launchAt(WidgetTester tester, String location) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(const ProviderScope(child: MyApp()));
  await tester.pumpAndSettle();
  final router = GoRouter.of(
    tester.element(find.byKey(const ValueKey('onboarding-next'))),
  );
  router.go(location);
  await tester.pumpAndSettle();
  return router;
}
