import 'package:electricity_consumption_calculator/core/theme/app_theme.dart';
import 'package:electricity_consumption_calculator/features/auth/presentation/welcome_login_screen.dart';
import 'package:electricity_consumption_calculator/features/home/presentation/main_home_screen.dart';
import 'package:electricity_consumption_calculator/features/onboarding/presentation/onboarding_budget_energy_saving_screen.dart';
import 'package:electricity_consumption_calculator/features/onboarding/presentation/onboarding_calculate_your_bill_screen.dart';
import 'package:electricity_consumption_calculator/features/onboarding/presentation/onboarding_track_electricity_screen.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('Skip from the first onboarding screen opens Login and clears stack', (
    tester,
  ) async {
    final router = await _pumpOnboarding(tester);

    await tester.tap(find.byKey(const ValueKey('onboarding-skip')));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/welcome-login');
    expect(find.byKey(const ValueKey('welcome-login-screen')), findsOneWidget);
    expect(router.canPop(), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Skip from a later onboarding screen opens Login and clears stack', (
    tester,
  ) async {
    final router = await _pumpOnboarding(
      tester,
      initialLocation: '/onboarding/calculate-your-bill',
    );

    await tester.tap(find.byKey(const ValueKey('onboarding-skip')));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/welcome-login');
    expect(find.byKey(const ValueKey('welcome-login-screen')), findsOneWidget);
    expect(router.canPop(), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Skip works in Arabic RTL Dark Theme from the final onboarding screen', (
    tester,
  ) async {
    final router = await _pumpOnboarding(
      tester,
      initialLocation: '/onboarding/budget-energy-saving',
      theme: AppTheme.dark,
      locale: const Locale('ar', 'EG'),
    );

    expect(
      Directionality.of(tester.element(find.byKey(const ValueKey('onboarding-skip')))),
      TextDirection.rtl,
    );
    expect(
      Theme.of(tester.element(find.byKey(const ValueKey('onboarding-skip')))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byKey(const ValueKey('onboarding-skip')));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/welcome-login');
    expect(find.byKey(const ValueKey('welcome-login-screen')), findsOneWidget);
    expect(router.canPop(), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Next pushes the following step and system Back returns to previous', (
    tester,
  ) async {
    final router = await _pumpOnboarding(tester);

    await tester.tap(find.byKey(const ValueKey('onboarding-next')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('onboarding-calculate-your-bill-screen')),
      findsOneWidget,
    );
    expect(router.canPop(), isTrue);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingTrackElectricityScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Next and visible Previous preserve the onboarding sequence', (
    tester,
  ) async {
    await _pumpOnboarding(
      tester,
      initialLocation: '/onboarding/calculate-your-bill',
      viewportSize: const Size(800, 1200),
    );

    await tester.tap(find.byKey(const ValueKey('onboarding-next')));
    await tester.pumpAndSettle();
    expect(
      find.byType(OnboardingBudgetEnergySavingScreen),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('onboarding-budget-previous-header')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('onboarding-calculate-your-bill-screen')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

Future<GoRouter> _pumpOnboarding(
  WidgetTester tester, {
  String initialLocation = '/onboarding/track-your-electricity',
  ThemeData? theme,
  Locale locale = const Locale('en', 'US'),
  Size viewportSize = const Size(390, 844),
}) async {
  tester.view.physicalSize = viewportSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/onboarding/track-your-electricity',
        builder: (_, _) => const OnboardingTrackElectricityScreen(),
      ),
      GoRoute(
        path: '/onboarding/calculate-your-bill',
        builder: (_, _) => const OnboardingCalculateYourBillScreen(),
      ),
      GoRoute(
        path: '/onboarding/budget-energy-saving',
        builder: (_, _) => const OnboardingBudgetEnergySavingScreen(),
      ),
      GoRoute(
        path: '/welcome-login',
        builder: (_, _) => const WelcomeLoginScreen(),
      ),
      GoRoute(path: '/main-home', builder: (_, _) => const MainHomeScreen()),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      theme: theme ?? AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    ),
  );
  await tester.pumpAndSettle();
  return router;
}
