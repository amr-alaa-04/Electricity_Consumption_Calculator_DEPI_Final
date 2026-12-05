import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';
import 'package:electricity_consumption_calculator/core/theme/app_theme.dart';
import 'package:electricity_consumption_calculator/core/widgets/navigation/app_bottom_navigation_bar.dart';
import 'package:electricity_consumption_calculator/core/widgets/surfaces/app_surface_card.dart';
import 'package:electricity_consumption_calculator/features/tariff_management/presentation/tariff_management_screen.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders tariff disclaimer, active model, tiers, actions and history', (
    tester,
  ) async {
    await _pumpScreen(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(TariffManagementScreen)))!;

    expect(find.byKey(const ValueKey('tariff-management-screen')), findsOneWidget);
    expect(find.text(l10n.tariffManagementDisclaimerTitle), findsOneWidget);
    expect(find.text(l10n.tariffManagementActiveModel), findsOneWidget);
    expect(find.text(l10n.tariffManagementCurrentUsage), findsOneWidget);
    for (final tier in ['1', '2', '3', '4', '5', '6-7']) {
      expect(find.byKey(ValueKey('tariff-management-tier-$tier')), findsOneWidget);
    }
    expect(find.text('0.58'), findsOneWidget);
    expect(find.text('1.25'), findsOneWidget);
    expect(find.text(l10n.tariffManagementEditTiers), findsOneWidget);
    expect(find.text(l10n.tariffManagementHistoryTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit action opens the local tier editor and controls its draft', (
    tester,
  ) async {
    await _pumpScreen(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(TariffManagementScreen)))!;

    final editButton = find.byKey(const ValueKey('tariff-management-edit-button'));
    await tester.ensureVisible(editButton);
    await tester.pumpAndSettle();
    await tester.tap(editButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('tariff-management-tier-editor')), findsOneWidget);
    expect(find.text(l10n.tariffManagementEditTierFour), findsOneWidget);
    final priceField = tester.widget<TextField>(
      find.byKey(const ValueKey('tariff-management-price-field')),
    );
    expect(priceField.controller?.text, '1.25');

    await tester.tap(find.byKey(const ValueKey('tariff-management-price-increment')));
    await tester.pump();
    expect(priceField.controller?.text, '1.30');

    await tester.tap(find.byKey(const ValueKey('tariff-management-editor-save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tariff-management-tier-editor')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings remains selected and tariff model opens in RTL Dark Theme', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpScreen(
      tester,
      theme: AppTheme.dark,
      locale: const Locale('ar', 'EG'),
    );

    final screen = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(screen.backgroundColor, AppColorPalette.dark.background);
    final tierFour = tester.widget<AppSurfaceCard>(
      find.byKey(const ValueKey('tariff-management-tier-4')),
    );
    expect(tierFour.backgroundColor, AppColorPalette.dark.surfaceContainerLow);
    expect(find.text('الشريحة الرابعة'), findsOneWidget);
    expect(
      tester.widget<AppBottomNavigationBar>(find.byType(AppBottomNavigationBar)).currentIndex,
      4,
    );
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  ThemeData? theme,
  Locale locale = const Locale('en', 'US'),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: theme ?? AppTheme.light,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const TariffManagementScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
