import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../core/database/active_meter_controller.dart';
import '../core/notifications/notification_service.dart';

import '../features/auth/presentation/controllers/auth_controller.dart';
import '../features/auth/presentation/create_account_screen.dart';
import '../features/auth/presentation/welcome_login_screen.dart';
import '../features/auth/presentation/widgets/budget_auth_guard.dart';
import '../features/analytics/presentation/analytics_screen.dart';
import '../features/appliances/presentation/appliances_management_screen.dart';
import '../features/bill_breakdown/presentation/bill_breakdown_screen.dart';
import '../features/budget/presentation/budget_management_screen.dart';
import '../features/home/presentation/main_home_screen.dart';
import '../features/onboarding/presentation/onboarding_budget_energy_saving_screen.dart';
import '../features/onboarding/presentation/onboarding_calculate_your_bill_screen.dart';
import '../features/onboarding/presentation/onboarding_track_electricity_screen.dart';
import '../features/readings/presentation/meter_scanner_screen.dart';
import '../features/readings/presentation/meter_selection_screen.dart';
import '../features/readings/presentation/meter_setup_screen.dart';
import '../features/readings/presentation/reading_history_screen.dart';
import '../features/readings/presentation/readings_screen.dart';
import '../features/readings/presentation/widgets/reading_input_methods.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/tariff_management/presentation/tariff_management_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final isAuthenticated = Get.isRegistered<AuthController>() &&
      Get.find<AuthController>().isAuthenticated.value;
  final hasActiveMeter = Get.isRegistered<ActiveMeterController>() &&
      Get.find<ActiveMeterController>().activeMeter.value != null;
  final initialRoute = isAuthenticated
      ? (hasActiveMeter ? '/main-home' : '/meter-setup')
      : '/onboarding/track-your-electricity';

  final router = GoRouter(
    initialLocation: initialRoute,
    routes: [
      GoRoute(
        path: '/',
        redirect: (_, _) => '/onboarding/track-your-electricity',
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
        redirect: (_, _) {
          if (Get.isRegistered<ActiveMeterController>() &&
              Get.find<ActiveMeterController>().isDigitalPrepaid) {
            return '/main-home';
          }
          return null;
        },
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
        path: '/meter-scanner',
        redirect: (_, _) {
          if (Get.isRegistered<ActiveMeterController>() &&
              Get.find<ActiveMeterController>().isDigitalPrepaid) {
            return '/main-home';
          }
          return null;
        },
        builder: (_, _) => const MeterScannerScreen(),
      ),
      GoRoute(
        path: '/reading-history',
        redirect: (_, _) {
          if (Get.isRegistered<ActiveMeterController>() &&
              Get.find<ActiveMeterController>().isDigitalPrepaid) {
            return '/main-home';
          }
          return null;
        },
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
        builder: (_, _) => BudgetAuthGuard.isAuthorized()
            ? const BudgetManagementScreen()
            : const BudgetAuthGateScreen(),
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
        builder: (_, _) => const BillBreakdownScreen(),
      ),
      GoRoute(
        path: '/meter-setup',
        builder: (_, _) => const MeterSetupScreen(),
      ),
      GoRoute(
        path: '/meter-selection',
        builder: (_, _) => const MeterSelectionScreen(),
      ),
      GoRoute(
        path: '/create-account',
        builder: (_, _) => const CreateAccountScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.explore_off_outlined, size: 48),
                const SizedBox(height: 12),
                Text(
                  'Route not found: ${state.uri.path}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.go('/main-home'),
                  child: const Text('Go Home'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  NotificationService.attachRouter(router);
  ref.onDispose(router.dispose);
  return router;
});
