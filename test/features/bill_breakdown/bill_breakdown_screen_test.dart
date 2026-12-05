import 'package:electricity_consumption_calculator/core/widgets/navigation/app_bottom_navigation_bar.dart';
import 'package:electricity_consumption_calculator/core/theme/app_colors.dart';
import 'package:electricity_consumption_calculator/features/bill_breakdown/presentation/widgets/bill_regulatory_disclaimer.dart';
import 'package:electricity_consumption_calculator/features/bill_breakdown/presentation/bill_breakdown_screen.dart';
import 'package:electricity_consumption_calculator/features/bill_breakdown/presentation/widgets/bill_saving_insight.dart';
import 'package:electricity_consumption_calculator/features/bill_breakdown/presentation/widgets/bill_breakdown_header.dart';
import 'package:electricity_consumption_calculator/features/bill_breakdown/presentation/widgets/bill_summary_hero.dart';
import 'package:electricity_consumption_calculator/features/bill_breakdown/presentation/widgets/bill_tariff_tier_card.dart';
import 'package:electricity_consumption_calculator/features/bill_breakdown/presentation/widgets/bill_fees_breakdown.dart';
import 'package:electricity_consumption_calculator/features/bill_breakdown/data/bill_breakdown_demo_data.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:electricity_consumption_calculator/features/bill_breakdown/presentation/widgets/bill_breakdown_actions.dart';
import 'package:electricity_consumption_calculator/main.dart';

void main() {
  testWidgets('regulatory disclaimer renders its Arabic copy', (tester) async {
    await tester.pumpWidget(
      _localizedApp(
        const Locale('ar', 'EG'),
        Builder(
          builder: (context) => Scaffold(
            body: BillRegulatoryDisclaimer(
              l10n: AppLocalizations.of(context)!,
            ),
          ),
        ),
      ),
    );

    final l10n = AppLocalizations.of(
      tester.element(find.byType(BillRegulatoryDisclaimer)),
    )!;
    expect(find.text(l10n.billBreakdownDisclaimerTitle), findsOneWidget);
    expect(find.text(l10n.billBreakdownDisclaimerBody), findsOneWidget);
  });

  testWidgets('summary hero renders demo values in English LTR', (tester) async {
    await tester.pumpWidget(
      _localizedApp(
        const Locale('en', 'US'),
        Builder(
          builder: (context) => Scaffold(
            body: BillSummaryHero(
              l10n: AppLocalizations.of(context)!,
              summary: BillBreakdownDemoData.summary,
            ),
          ),
        ),
      ),
    );

    final l10n = AppLocalizations.of(tester.element(find.byType(BillSummaryHero)))!;
    expect(find.text(l10n.billBreakdownActiveTierTemplate(4)), findsOneWidget);
    expect(find.text('485.50'), findsOneWidget);
    expect(find.textContaining('342'), findsOneWidget);
    expect(find.text(l10n.billBreakdownTariffModel), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(BillSummaryHero))),
      TextDirection.ltr,
    );
  });

  testWidgets('savings insight marks sample savings as an estimate in Arabic', (
    tester,
  ) async {
    await tester.pumpWidget(
      _localizedApp(
        const Locale('ar', 'EG'),
        Builder(
          builder: (context) => Scaffold(
            body: BillSavingInsight(
              l10n: AppLocalizations.of(context)!,
              data: BillBreakdownDemoData.savings,
            ),
          ),
        ),
      ),
    );

    final l10n = AppLocalizations.of(
      tester.element(find.byType(BillSavingInsight)),
    )!;
    expect(find.text(l10n.billBreakdownSavingsTitle), findsOneWidget);
    expect(
      find.text(l10n.billBreakdownSavingsDescription(4, 42, 3, 112)),
      findsOneWidget,
    );
    expect(find.text(l10n.billBreakdownSavingsEstimateNote), findsOneWidget);
  });

  testWidgets('progressive tariff screen displays every tier and exact samples', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _localizedApp(const Locale('en', 'US'), _billBreakdownScreen()),
    );

    expect(find.byType(BillTariffTierCard), findsNWidgets(5));
    expect(find.byType(BillFeesBreakdown), findsOneWidget);
    for (var tier = 1; tier <= 5; tier++) {
      expect(find.byKey(ValueKey('bill-tariff-tier-card-$tier')), findsOneWidget);
    }
    final l10n = AppLocalizations.of(
      tester.element(find.byType(BillBreakdownScreen)),
    )!;
    expect(
      find.text(l10n.billBreakdownTierAllocationRateTemplate('50', '0.58')),
      findsOneWidget,
    );
    expect(find.text('50 / 50 kWh'), findsNWidgets(2));
    expect(find.text('142 / 150 kWh'), findsOneWidget);
    expect(find.text('177.50'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tier 4 has active styling and tier 5 is visually muted', (
    tester,
  ) async {
    await tester.pumpWidget(
      _localizedApp(const Locale('en', 'US'), _billBreakdownScreen()),
    );

    final activeCard = tester.widget<Container>(
      find
          .descendant(
            of: find.byKey(const ValueKey('bill-tariff-tier-card-4')),
            matching: find.byType(Container),
          )
          .first,
    );
    final activeDecoration = activeCard.decoration! as BoxDecoration;
    expect(activeDecoration.border!.top.width, 2);
    expect(activeDecoration.border!.top.color, AppColors.primary);

    final mutedTier = find.ancestor(
      of: find.byKey(const ValueKey('bill-tariff-tier-card-5')),
      matching: find.byType(Opacity),
    );
    expect(tester.widget<Opacity>(mutedTier).opacity, 0.7);
  });

  testWidgets('tariff cards render in Arabic RTL and English LTR', (tester) async {
    for (final locale in [const Locale('ar', 'EG'), const Locale('en', 'US')]) {
      await tester.pumpWidget(
        _localizedApp(locale, _billBreakdownScreen()),
      );
      expect(find.byType(BillTariffTierCard), findsNWidgets(5));
      expect(
        Directionality.of(tester.element(find.byType(BillBreakdownScreen))),
        locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('fees breakdown displays every supplied fee and total value', (
    tester,
  ) async {
    await tester.pumpWidget(
      _localizedApp(
        const Locale('en', 'US'),
        Builder(
          builder: (context) => Scaffold(
            body: BillFeesBreakdown(
              l10n: AppLocalizations.of(context)!,
              data: BillBreakdownDemoData.fees,
              consumptionKwh: BillBreakdownDemoData.summary.usageKwh,
            ),
          ),
        ),
      ),
    );

    final l10n = AppLocalizations.of(tester.element(find.byType(BillFeesBreakdown)))!;
    expect(find.text(l10n.billBreakdownFeesTitle), findsOneWidget);
    expect(find.text(l10n.billBreakdownCustomerServiceFeeForTier(4)), findsOneWidget);
    expect(find.text(l10n.billBreakdownMunicipalFees), findsOneWidget);
    expect(find.text(l10n.billBreakdownConsumptionSubtotalTemplate(342)), findsOneWidget);
    expect(find.text(l10n.billBreakdownPreviousAccumulatedFees), findsOneWidget);
    expect(find.text('11.00 ${l10n.homeCurrency}'), findsOneWidget);
    expect(find.text('6.00 ${l10n.homeCurrency}'), findsOneWidget);
    expect(find.text('323.50 ${l10n.homeCurrency}'), findsOneWidget);
    expect(find.text('145.00 ${l10n.homeCurrency}'), findsOneWidget);
    final totalValue = tester.widget<Text>(
      find.byKey(const ValueKey('bill-breakdown-final-total-value')),
    );
    expect(totalValue.textSpan!.toPlainText(), contains('485.50'));
    expect(find.text(l10n.billBreakdownFinalEstimatedTotal), findsOneWidget);
  });

  testWidgets('fees screen supports RTL/LTR, ordering, scroll, and narrow widths', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final locale in [const Locale('ar', 'EG'), const Locale('en', 'US')]) {
      await tester.pumpWidget(_localizedApp(locale, _billBreakdownScreen()));
      final tierFive = find.byKey(const ValueKey('bill-tariff-tier-card-5'));
      final fees = find.byType(BillFeesBreakdown);
      final actions = find.byType(BillBreakdownActions);
      expect(fees, findsOneWidget);
      expect(actions, findsOneWidget);
      expect(find.byKey(const ValueKey('bill-breakdown-edit-reading')), findsOneWidget);
      expect(find.byKey(const ValueKey('bill-breakdown-save-history')), findsOneWidget);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(BillBreakdownScreen)),
      )!;
      expect(find.text(l10n.billBreakdownEditReading), findsOneWidget);
      expect(find.text(l10n.billBreakdownSaveToHistory), findsOneWidget);
      expect(tester.getTopLeft(fees).dy, greaterThan(tester.getBottomRight(tierFive).dy));
      expect(
        Directionality.of(tester.element(find.byType(BillBreakdownScreen))),
        locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(find.byType(AppBottomNavigationBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('save to history shows localized unavailable feedback', (
    tester,
  ) async {
    for (final locale in [const Locale('en', 'US'), const Locale('ar', 'EG')]) {
      await tester.pumpWidget(
        _localizedApp(locale, _billBreakdownScreen()),
      );

      final saveButton = find.byKey(const ValueKey('bill-breakdown-save-history'));
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(BillBreakdownScreen)),
      )!;
      expect(find.text(l10n.billBreakdownHistoryUnavailable), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('edit reading opens the existing Readings route', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();
    GoRouter.of(
      tester.element(find.byKey(const ValueKey('onboarding-next'))),
    ).go('/main-home');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Analytics').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('analytics-screen')), findsOneWidget);

    final simulatorCta = find.byKey(
      const ValueKey('analytics-savings-teaser-cta'),
    );
    await tester.ensureVisible(simulatorCta);
    await tester.tap(simulatorCta);
    await tester.pumpAndSettle();

    final editButton = find.byKey(const ValueKey('bill-breakdown-edit-reading'));
    await tester.ensureVisible(editButton);
    await tester.tap(editButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byKey(const ValueKey('readings-screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('header renders localized title in Arabic RTL and wires actions', (
    tester,
  ) async {
    var backPressed = false;
    var pdfPressed = false;
    var sharePressed = false;

    await tester.pumpWidget(
      _localizedApp(
        const Locale('ar', 'EG'),
        Scaffold(
          body: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context)!;
              return BillBreakdownHeader(
                l10n: l10n,
                onBackPressed: () => backPressed = true,
                onPdfPressed: () => pdfPressed = true,
                onSharePressed: () => sharePressed = true,
              );
            },
          ),
        ),
      ),
    );

    final l10n = AppLocalizations.of(tester.element(find.byType(BillBreakdownHeader)))!;
    expect(find.text(l10n.billBreakdownTitle), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(BillBreakdownHeader))),
      TextDirection.rtl,
    );

    await tester.tap(find.byKey(const ValueKey('bill-breakdown-back')));
    await tester.tap(find.byKey(const ValueKey('bill-breakdown-export-pdf')));
    await tester.tap(find.byKey(const ValueKey('bill-breakdown-share')));
    expect(backPressed, isTrue);
    expect(pdfPressed, isTrue);
    expect(sharePressed, isTrue);
  });

  testWidgets('header supports English LTR layout', (tester) async {
    await tester.pumpWidget(
      _localizedApp(
        const Locale('en', 'US'),
        Scaffold(
          body: Builder(
            builder: (context) => BillBreakdownHeader(
              l10n: AppLocalizations.of(context)!,
              onBackPressed: () {},
              onPdfPressed: () {},
              onSharePressed: () {},
            ),
          ),
        ),
      ),
    );

    final l10n = AppLocalizations.of(tester.element(find.byType(BillBreakdownHeader)))!;
    expect(find.text(l10n.billBreakdownTitle), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(BillBreakdownHeader))),
      TextDirection.ltr,
    );
  });

  testWidgets('screen shell keeps Analytics selected and bottom navigation fixed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _localizedApp(const Locale('ar', 'EG'), _billBreakdownScreen()),
    );

    final navFinder = find.byType(AppBottomNavigationBar);
    expect(navFinder, findsOneWidget);
    expect(tester.widget<AppBottomNavigationBar>(navFinder).currentIndex, 2);
    final initialNavTop = tester.getTopLeft(navFinder).dy;

    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -300));
    await tester.pump();

    expect(navFinder, findsOneWidget);
    expect(
      tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels,
      greaterThan(0),
    );
    expect(find.byType(BillRegulatoryDisclaimer), findsOneWidget);
    expect(find.byType(BillSummaryHero), findsOneWidget);
    expect(find.byType(BillSavingInsight), findsOneWidget);
    expect(find.byType(BillTariffTierCard), findsNWidgets(5));
    expect(find.byType(BillFeesBreakdown), findsOneWidget);
    expect(find.byType(BillBreakdownActions), findsOneWidget);
    for (final section in [
      find.byType(BillRegulatoryDisclaimer),
      find.byType(BillSummaryHero),
      find.byType(BillSavingInsight),
    ]) {
      expect(tester.getSize(section).longestSide, greaterThan(0));
    }
    expect(tester.getTopLeft(navFinder).dy, initialNavTop);
    expect(tester.takeException(), isNull);
  });

  testWidgets('screen shell supports English LTR', (tester) async {
    await tester.pumpWidget(
      _localizedApp(const Locale('en', 'US'), _billBreakdownScreen()),
    );

    expect(
      Directionality.of(tester.element(find.byType(BillBreakdownScreen))),
      TextDirection.ltr,
    );
    expect(find.byType(AppBottomNavigationBar), findsOneWidget);
    expect(find.byType(BillRegulatoryDisclaimer), findsOneWidget);
    expect(find.byType(BillSummaryHero), findsOneWidget);
    expect(find.byType(BillSavingInsight), findsOneWidget);
    expect(find.byType(BillTariffTierCard), findsNWidgets(5));
    expect(find.byType(BillBreakdownActions), findsOneWidget);
  });
}

Widget _localizedApp(Locale locale, Widget home) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: locale,
  home: home,
);

BillBreakdownScreen _billBreakdownScreen() => BillBreakdownScreen(
  summary: BillBreakdownDemoData.summary,
  savingInsight: BillBreakdownDemoData.savings,
  tariffTiers: BillBreakdownDemoData.tariffTiers,
  fees: BillBreakdownDemoData.fees,
);
