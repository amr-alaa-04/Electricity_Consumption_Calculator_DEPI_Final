import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import 'package:electricity_consumption_calculator/core/storage/key_value_store.dart';
import 'package:electricity_consumption_calculator/core/widgets/navigation/app_bottom_navigation_bar.dart';
import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';
import 'package:electricity_consumption_calculator/core/theme/app_theme.dart';
import 'package:electricity_consumption_calculator/features/auth/presentation/controllers/auth_controller.dart';
import 'package:electricity_consumption_calculator/features/home/presentation/main_home_screen.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';
import 'package:electricity_consumption_calculator/main.dart';

void main() {
  tearDown(Get.reset);
  testWidgets('Home scaffold uses the active theme background role', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const MainHomeScreen(),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    );
    final home = tester.widget<Scaffold>(find.byKey(const ValueKey('main-home-screen')));
    expect(home.backgroundColor, AppColorPalette.dark.background);
  });

  testWidgets('Main Home dashboard renders in Arabic RTL and English LTR', (
    tester,
  ) async {
    Widget app(Locale locale) => MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const MainHomeScreen(),
    );

    await tester.pumpWidget(app(const Locale('ar', 'EG')));
    expect(
      Directionality.of(tester.element(find.byKey(const ValueKey('main-home-screen')))),
      TextDirection.rtl,
    );
    expect(find.text('استهلاك الشهر الحالي'), findsOneWidget);
    expect(find.text('الميزانية الشهرية'), findsOneWidget);
    expect(find.byKey(const ValueKey('home-budget-progress')), findsOneWidget);

    await tester.pumpWidget(app(const Locale('en', 'US')));
    expect(
      Directionality.of(tester.element(find.byKey(const ValueKey('main-home-screen')))),
      TextDirection.ltr,
    );
    expect(find.text('Current month consumption'), findsOneWidget);
    expect(find.text('Monthly budget'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login navigates to Meter Setup when no meters exist', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Get.put<AuthController>(
      AuthController(store: _MemoryKeyValueStore()),
      permanent: true,
    );

    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byKey(const ValueKey('onboarding-next')))).go('/welcome-login');
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('welcome-identifier')),
      'user@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('welcome-password')),
      'secret123',
    );
    await tester.tap(find.byKey(const ValueKey('welcome-login-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('meter-setup-screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home budget card opens Budget Management when authenticated', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = Get.put<AuthController>(
      AuthController(store: _MemoryKeyValueStore()),
      permanent: true,
    );
    auth.isAuthenticated.value = true;
    auth.isGuest.value = false;

    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();
    GoRouter.of(
      tester.element(find.byKey(const ValueKey('onboarding-next'))),
    ).go('/main-home');
    await tester.pumpAndSettle();

    final budgetCard = find.byKey(const ValueKey('home-budget-card'));
    await tester.ensureVisible(budgetCard);
    await tester.tap(budgetCard);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('budget-management-screen')), findsOneWidget);
    expect(
      GoRouterState.of(
        tester.element(find.byKey(const ValueKey('budget-management-screen'))),
      ).uri.path,
      '/budget',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Guest user sees sign-in dialog when tapping Budget', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = Get.put<AuthController>(
      AuthController(store: _MemoryKeyValueStore()),
      permanent: true,
    );
    await auth.enterGuestMode();

    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();
    GoRouter.of(
      tester.element(find.byKey(const ValueKey('onboarding-next'))),
    ).go('/main-home');
    await tester.pumpAndSettle();

    final budgetCard = find.byKey(const ValueKey('home-budget-card'));
    await tester.ensureVisible(budgetCard);
    await tester.tap(budgetCard);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('budget-auth-required-dialog')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('budget-auth-signin-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('welcome-login-screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Calculate Bill shortcut opens Bill Breakdown and Back returns Home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();
    final router = GoRouter.of(
      tester.element(find.byKey(const ValueKey('onboarding-next'))),
    );
    router.go('/main-home');
    await tester.pumpAndSettle();

    final homeL10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('main-home-screen'))),
    )!;
    final calculateBill = find.text(homeL10n.homeActionCalculateBill);
    await tester.ensureVisible(calculateBill);
    await tester.tap(calculateBill);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('bill-breakdown-screen')), findsOneWidget);
    expect(router.state.uri.path, '/bill-breakdown');

    await tester.tap(find.byKey(const ValueKey('bill-breakdown-back')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('main-home-screen')), findsOneWidget);
    expect(router.state.uri.path, '/main-home');
    expect(tester.takeException(), isNull);
  });

  testWidgets('/budget directly renders Budget Management when authenticated', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = Get.put<AuthController>(
      AuthController(store: _MemoryKeyValueStore()),
      permanent: true,
    );
    auth.isAuthenticated.value = true;
    auth.isGuest.value = false;

    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();
    GoRouter.of(
      tester.element(find.byKey(const ValueKey('onboarding-next'))),
    ).go('/budget');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('budget-management-screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home and Readings navigation works from tabs and quick action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = Get.put<AuthController>(
      AuthController(store: _MemoryKeyValueStore()),
      permanent: true,
    );
    auth.isAuthenticated.value = true;
    auth.isGuest.value = false;

    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();
    GoRouter.of(
      tester.element(find.byKey(const ValueKey('onboarding-next'))),
    ).go('/main-home');
    await tester.pumpAndSettle();

    // Home -> Reading History, then Reading History -> Analytics.
    await tester.tap(find.text('Readings').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reading-history-screen')), findsOneWidget);

    await tester.tap(find.text('Budget').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('budget-management-screen')), findsOneWidget);
    expect(
      GoRouterState.of(
        tester.element(find.byKey(const ValueKey('budget-management-screen'))),
      ).uri.path,
      '/budget',
    );
    final budgetNavigation = tester.widget<AppBottomNavigationBar>(
      find.byType(AppBottomNavigationBar),
    );
    expect(budgetNavigation.currentIndex, 3);

    // Budget -> Readings tab opens Screen 16.
    await tester.tap(find.text('Readings').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reading-history-screen')), findsOneWidget);

    // Screen 16 -> Add Reading opens Screen 14.
    final addReading = find.byKey(const ValueKey('reading-history-add-reading'));
    await tester.scrollUntilVisible(
      addReading,
      300,
      scrollable: find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(addReading);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('readings-screen')), findsOneWidget);

    // Analytics route -> Simulator -> Screen 19 -> Edit Reading -> Screen 14.
    GoRouter.of(
      tester.element(find.byKey(const ValueKey('readings-screen'))),
    ).go('/analytics');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('analytics-screen')), findsOneWidget);
    final simulatorCta = find.byKey(
      const ValueKey('analytics-savings-teaser-cta'),
    );
    await tester.ensureVisible(simulatorCta);
    await tester.tap(simulatorCta);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('bill-breakdown-screen')), findsOneWidget);

    final editReading = find.byKey(const ValueKey('bill-breakdown-edit-reading'));
    await tester.ensureVisible(editReading);
    await tester.tap(editReading);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('readings-screen')), findsOneWidget);

    // Screen 14 -> Readings tab returns to Screen 16.
    await tester.tap(find.text('Readings').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('reading-history-screen')), findsOneWidget);

    // Screen 16 -> Home and Home -> Budget both remain available.
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('main-home-screen')), findsOneWidget);
    await tester.tap(find.text('Budget').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('budget-management-screen')), findsOneWidget);

    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('main-home-screen')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Home quick action continues opening Screen 14.
    final recordReadingAction = find.text('Record reading');
    await tester.ensureVisible(recordReadingAction);
    await tester.tap(recordReadingAction);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('readings-screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Main Home adapts to a narrow Arabic viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar', 'EG'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: MainHomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('main-home-screen')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-budget-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-trend-card')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _MemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }
}
