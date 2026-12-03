import 'package:electricity_consumption_calculator/core/widgets/navigation/app_bottom_navigation_bar.dart';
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
