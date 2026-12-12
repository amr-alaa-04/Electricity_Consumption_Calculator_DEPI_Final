import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';
import 'package:electricity_consumption_calculator/core/theme/app_theme.dart';
import 'package:electricity_consumption_calculator/core/widgets/surfaces/app_surface_card.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/entities/appliance_management_summary.dart';
import 'package:electricity_consumption_calculator/features/appliances/presentation/widgets/appliance_dashboard_summary_card.dart';
import 'package:electricity_consumption_calculator/features/home/presentation/controllers/home_dashboard_controller.dart';
import 'package:electricity_consumption_calculator/features/home/presentation/widgets/home_consumption_card.dart';
import 'package:electricity_consumption_calculator/features/onboarding/data/onboarding_demo_data.dart';
import 'package:electricity_consumption_calculator/features/onboarding/presentation/onboarding_track_electricity_screen.dart';
import 'package:electricity_consumption_calculator/features/onboarding/presentation/widgets/onboarding_tariff_preview.dart';
import 'package:electricity_consumption_calculator/features/readings/presentation/widgets/reading_scanner_viewfinder.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('scanner uses dark palette surfaces and readable OCR status', (
    tester,
  ) async {
    await _pumpDarkLocalized(
      tester,
      (context, l10n) => ReadingScannerViewfinder(
        l10n: l10n,
        readingDigits: '14892',
        readingFraction: '.4',
        accuracyPercent: 99,
        ocrVersion: '1.0',
        onFlashPressed: () {},
        onRetakePressed: () {},
      ),
    );

    final scannerCard = tester.widget<AppSurfaceCard>(find.byType(AppSurfaceCard));
    expect(scannerCard.backgroundColor, AppColorPalette.dark.background);

    final l10n = AppLocalizations.of(tester.element(find.byType(ReadingScannerViewfinder)))!;
    final status = tester.widget<Text>(find.text(l10n.readingsOcrSuccess(99)));
    expect(status.style?.color, AppColorPalette.dark.onPrimaryContainer);

    final gradients = find.descendant(
      of: find.byType(ReadingScannerViewfinder),
      matching: find.byWidgetPredicate(
        (widget) => widget is DecoratedBox && (widget.decoration as BoxDecoration).gradient != null,
      ),
    );
    final scannerGradient =
        tester.widget<DecoratedBox>(gradients.first).decoration as BoxDecoration;
    expect(
      (scannerGradient.gradient! as LinearGradient).colors,
      [
        AppColorPalette.dark.surface,
        AppColorPalette.dark.background,
        AppColorPalette.dark.surfaceContainerHigh,
      ],
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home consumption text remains readable across its dark gradient', (
    tester,
  ) async {
    await _pumpDarkLocalized(
      tester,
      (context, l10n) => HomeConsumptionCard(l10n: l10n),
    );
    final context = tester.element(find.byType(HomeConsumptionCard));
    final l10n = AppLocalizations.of(context)!;
    final palette = AppColorPalette.dark;

    final gradientContainer = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(HomeConsumptionCard),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Container &&
                  (widget.decoration is BoxDecoration) &&
                  (widget.decoration! as BoxDecoration).gradient != null,
            ),
          )
          .first,
    );
    final gradient = (gradientContainer.decoration! as BoxDecoration).gradient! as LinearGradient;
    expect(gradient.colors, [
      palette.primaryContainer,
      palette.secondaryContainer,
      palette.surfaceContainerHigh,
    ]);

    final title = tester.widget<Text>(find.text(l10n.homeCurrentConsumption));
    expect(title.style?.color, palette.secondaryFixed);
    final metricLabel = tester.widget<Text>(find.text(l10n.homeTotalEnergy));
    expect(metricLabel.style?.color, palette.onSurfaceVariant);
    final dash = Get.find<HomeDashboardController>();
    final value = tester.widget<Text>(
      find.descendant(
        of: find.byType(HomeConsumptionCard),
        matching: find.text(dash.currentConsumptionKwh.value),
      ),
    );
    expect(value.style?.color, palette.onSurface);
    expect(tester.takeException(), isNull);
  });

  testWidgets('appliance summary uses readable foregrounds on its dark surface', (
    tester,
  ) async {
    await _pumpDarkLocalized(
      tester,
      (context, l10n) => ApplianceDashboardSummaryCard(
        l10n: l10n,
        summary: const ApplianceManagementSummary(
          activeApplianceCount: 5,
          efficiencyPercent: 84,
          totalMonthlyConsumptionKwh: 342,
          estimatedMonthlyCostEgp: 485.5,
          tariffTierNumber: 4,
          largestConsumerApplianceId: 'ac',
          largestConsumerSharePercent: 42,
        ),
        largestConsumerName: 'Living room air conditioner',
        onAnalyzePressed: () {},
      ),
    );

    final value = tester.widget<Text>(find.text('342'));
    expect(value.style?.color, AppColorPalette.dark.onPrimaryContainer);
    final largestConsumer = tester.widget<Text>(
      find.textContaining('Living room air conditioner'),
    );
    expect(
      largestConsumer.style?.color,
      AppColorPalette.dark.onPrimaryContainer.withValues(alpha: 0.9),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('tariff preview uses primary-container foreground contrast', (
    tester,
  ) async {
    await _pumpDarkLocalized(
      tester,
      (context, l10n) => OnboardingTariffPreview(l10n: l10n),
    );
    final context = tester.element(find.byType(OnboardingTariffPreview));
    final l10n = AppLocalizations.of(context)!;
    final activeTier = l10n.onboardingBillTierRangeTemplate(
      OnboardingDemoData.billTierTwoNumber,
      OnboardingDemoData.billTierTwoRangeStartKwh,
      OnboardingDemoData.billTierTwoRangeEndKwh,
    );
    final tierText = tester.widget<Text>(find.text(activeTier));
    expect(tierText.style?.color, AppColorPalette.dark.onPrimaryContainer);
    expect(tester.takeException(), isNull);
  });

  testWidgets('track-electricity tier card has readable dark foregrounds', (
    tester,
  ) async {
    await _pumpDarkScreen(tester, const OnboardingTrackElectricityScreen());
    final context = tester.element(find.byType(OnboardingTrackElectricityScreen));
    final l10n = AppLocalizations.of(context)!;
    final example = l10n.onboardingTierExampleTemplate(
      OnboardingDemoData.exampleTierLimitKwh,
    );
    final exampleText = tester.widget<Text>(find.text(example));
    expect(exampleText.style?.color, AppColorPalette.dark.onPrimaryContainer);
    expect(tester.widget<Icon>(find.byIcon(Icons.equalizer)).color, AppColorPalette.dark.primary);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpDarkLocalized(
  WidgetTester tester,
  Widget Function(BuildContext context, AppLocalizations l10n) builder,
) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) => Scaffold(
          body: SingleChildScrollView(
            child: builder(context, AppLocalizations.of(context)!),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _pumpDarkScreen(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: screen,
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}
