import 'package:electricity_consumption_calculator/core/storage/key_value_store.dart';
import 'package:electricity_consumption_calculator/core/storage/secure_key_value_store.dart';
import 'package:electricity_consumption_calculator/core/widgets/navigation/app_bottom_navigation_bar.dart';
import 'package:electricity_consumption_calculator/core/theme/app_colors.dart';
import 'package:electricity_consumption_calculator/features/settings/presentation/settings_screen.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  Future<void> pumpSettings(
    WidgetTester tester, {
    required Locale locale,
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = _MemoryKeyValueStore();
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SettingsScreen()),
        GoRoute(path: '/main-home', builder: (_, _) => const SizedBox.shrink()),
        GoRoute(path: '/reading-history', builder: (_, _) => const SizedBox.shrink()),
        GoRoute(path: '/analytics', builder: (_, _) => const SizedBox.shrink()),
        GoRoute(path: '/appliances', builder: (_, _) => const SizedBox.shrink()),
        GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [keyValueStoreProvider.overrideWithValue(store)],
        child: MaterialApp.router(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders the Settings sections and selects Settings navigation', (
    tester,
  ) async {
    await pumpSettings(tester, locale: const Locale('en', 'US'));
    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsScreen)))!;

    expect(find.byKey(const ValueKey('settings-screen')), findsOneWidget);
    expect(find.text(l10n.settingsTitle), findsWidgets);
    expect(find.text('أحمد مصطفى'), findsOneWidget);
    expect(find.text(l10n.settingsAccountPreferencesTitle), findsOneWidget);
    expect(find.text(l10n.settingsAppearanceLanguageTitle), findsOneWidget);
    expect(find.text(l10n.settingsNotificationsTitle), findsOneWidget);
    expect(find.text(l10n.settingsAboutTitle), findsOneWidget);
    expect(find.text(l10n.settingsLogout), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-logout-button')), findsOneWidget);
    expect(
      tester
          .widget<AppBottomNavigationBar>(
            find.byType(AppBottomNavigationBar),
          )
          .currentIndex,
      4,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('supports Arabic RTL and scrolls content above fixed navigation', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      locale: const Locale('ar', 'EG'),
      size: const Size(340, 760),
    );
    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsScreen)))!;

    expect(find.text(l10n.settingsTitle), findsWidgets);
    expect(
      Directionality.of(tester.element(find.byKey(const ValueKey('settings-screen')))),
      TextDirection.rtl,
    );
    final navigation = find.byType(AppBottomNavigationBar);
    final navigationBeforeScroll = tester.getTopLeft(navigation);

    await tester.fling(
      find.byKey(const ValueKey('settings-content-scroll')),
      const Offset(0, -1000),
      1000,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('settings-logout-button')), findsOneWidget);
    expect(tester.getTopLeft(navigation), navigationBeforeScroll);
    expect(tester.takeException(), isNull);
  });

  testWidgets('appearance and alert controls update their local visual state', (
    tester,
  ) async {
    await pumpSettings(tester, locale: const Locale('en', 'US'));
    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsScreen)))!;

    final darkChoice = find.byKey(const ValueKey('settings-appearance-dark'));
    await tester.ensureVisible(darkChoice);
    final darkSelectionSurface = find
        .ancestor(of: darkChoice, matching: find.byType(Material))
        .first;
    expect(
      tester.widget<Material>(darkSelectionSurface).color,
      isNot(AppColors.surfaceContainerLowest),
    );
    await tester.tap(darkChoice);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Material>(darkSelectionSurface).color,
      AppColors.surfaceContainerLowest,
    );

    final budgetSwitch = find.byKey(const ValueKey('settings-alert-budget'));
    await tester.ensureVisible(budgetSwitch);
    await tester.tap(budgetSwitch);
    await tester.pump();
    expect(tester.widget<Switch>(budgetSwitch).value, isFalse);
    expect(find.text(l10n.settingsBudgetAlertDescription), findsOneWidget);
  });
}

class _MemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _values = {};

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
}
