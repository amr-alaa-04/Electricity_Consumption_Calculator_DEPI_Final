import 'package:electricity_consumption_calculator/core/widgets/navigation/app_bottom_navigation_bar.dart';
import 'package:electricity_consumption_calculator/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('/appliances opens Appliances Management with Appliances selected', (
    tester,
  ) async {
    final router = await _launchAt(tester, '/appliances');

    expect(find.byKey(const ValueKey('appliances-management-screen')), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/appliances');
    expect(
      tester.widget<AppBottomNavigationBar>(find.byType(AppBottomNavigationBar)).currentIndex,
      2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home Appliances tab opens the registered route', (tester) async {
    final router = await _launchAt(tester, '/main-home');

    await tester.tap(find.text('Appliances').last);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('appliances-management-screen')), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/appliances');
    expect(
      tester.widget<AppBottomNavigationBar>(find.byType(AppBottomNavigationBar)).currentIndex,
      2,
    );
  });

  testWidgets('Appliances tab keeps Home, Readings, and Budget destinations', (
    tester,
  ) async {
    final router = await _launchAt(tester, '/appliances');

    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('main-home-screen')), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/main-home');

    await tester.tap(find.text('Appliances').last);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/appliances');

    await tester.tap(find.text('Readings').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reading-history-screen')), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/reading-history');

    await tester.tap(find.text('Budget').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('budget-management-screen')), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/budget');
  });

  testWidgets('Readings, History, Analytics, and Bill Breakdown link to Appliances', (
    tester,
  ) async {
    final router = await _launchAt(tester, '/main-home');
    const sources = [
      '/readings',
      '/reading-history',
      '/analytics',
      '/bill-breakdown',
    ];

    for (final source in sources) {
      router.go(source);
      if (source == '/readings') {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
      } else {
        await tester.pumpAndSettle();
      }

      await tester.tap(find.text('Appliances').last);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('appliances-management-screen')), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, '/appliances');
      expect(
        tester.widget<AppBottomNavigationBar>(find.byType(AppBottomNavigationBar)).currentIndex,
        2,
      );
    }
    expect(tester.takeException(), isNull);
  });
}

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
