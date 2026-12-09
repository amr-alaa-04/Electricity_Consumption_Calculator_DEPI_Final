import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/presentation/create_account_screen.dart';
import '../features/auth/presentation/welcome_login_screen.dart';
import '../features/analytics/presentation/analytics_screen.dart';
import '../features/appliances/presentation/appliances_management_screen.dart';
import '../features/bill_breakdown/data/bill_breakdown_demo_data.dart';
import '../features/bill_breakdown/presentation/bill_breakdown_screen.dart';
import '../features/budget/presentation/budget_management_screen.dart';
import '../features/home/presentation/main_home_screen.dart';
import '../features/onboarding/presentation/onboarding_budget_energy_saving_screen.dart';
import '../features/onboarding/presentation/onboarding_calculate_your_bill_screen.dart';
import '../features/onboarding/presentation/onboarding_track_electricity_screen.dart';
import '../features/readings/presentation/reading_history_screen.dart';
import '../features/readings/presentation/readings_screen.dart';
import '../features/readings/presentation/widgets/reading_input_methods.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/tariff_management/presentation/tariff_management_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final hasActiveSession = Supabase.instance.client.auth.currentSession != null;

  final router = GoRouter(
    initialLocation: hasActiveSession
        ? '/main-home'
        : '/onboarding/track-your-electricity',
    redirect: (_, state) {
      final isLoggedIn = Supabase.instance.client.auth.currentSession != null;
      final path = state.matchedLocation;

      final isAuthOrOnboarding =
          path == '/' ||
              path.startsWith('/onboarding') ||
              path == '/welcome-login' ||
              path == '/create-account';

      if (isLoggedIn && isAuthOrOnboarding) {
        return '/main-home';
      }

      if (path == '/') {
        return '/onboarding/track-your-electricity';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (_, _) => Supabase.instance.client.auth.currentSession != null
            ? '/main-home'
            : '/onboarding/track-your-electricity',
      ),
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
      GoRoute(
        path: '/main-home',
        builder: (_, _) => const MainHomeScreen(),
      ),
      GoRoute(
        path: '/readings',
        builder: (_, state) => ReadingsScreen(
          initialInputMethod: switch (state.uri.queryParameters['method']) {
            'manual' => ReadingInputMethod.manual,
            'voice' => ReadingInputMethod.voice,
            'ocr' => ReadingInputMethod.camera,
            _ => ReadingInputMethod.camera,
          },
        ),
      ),
      GoRoute(
        path: '/reading-history',
        builder: (_, _) => const ReadingHistoryScreen(),
      ),
      GoRoute(
        path: '/analytics',
        builder: (_, _) => const AnalyticsScreen(),
      ),
      GoRoute(
        path: '/appliances',
        builder: (_, _) => const AppliancesManagementScreen(),
      ),
      GoRoute(
        path: '/budget',
        builder: (_, _) => const BudgetManagementScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, _) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/tariff-management',
        builder: (_, _) => const TariffManagementScreen(),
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
      GoRoute(
        path: '/create-account',
        builder: (_, _) => const CreateAccountScreen(),
      ),
    ],
    errorBuilder: (_, _) => const SizedBox.shrink(),
  );

  ref.onDispose(router.dispose);
  return router;
});