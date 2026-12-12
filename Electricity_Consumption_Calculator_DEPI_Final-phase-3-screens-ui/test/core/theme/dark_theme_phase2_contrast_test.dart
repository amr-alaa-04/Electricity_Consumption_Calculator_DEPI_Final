import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';
import 'package:electricity_consumption_calculator/core/theme/app_theme.dart';
import 'package:electricity_consumption_calculator/core/widgets/buttons/app_icon_button.dart';
import 'package:electricity_consumption_calculator/core/widgets/inputs/app_input_decoration.dart';
import 'package:electricity_consumption_calculator/features/analytics/domain/entities/analytics_summary.dart';
import 'package:electricity_consumption_calculator/features/analytics/domain/entities/appliance_consumption.dart';
import 'package:electricity_consumption_calculator/features/analytics/domain/entities/daily_consumption_point.dart';
import 'package:electricity_consumption_calculator/features/analytics/presentation/widgets/analytics_appliance_style.dart';
import 'package:electricity_consumption_calculator/features/analytics/presentation/widgets/analytics_consumption_chart.dart';
import 'package:electricity_consumption_calculator/features/analytics/presentation/widgets/analytics_tariff_status_card.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/entities/appliance.dart';
import 'package:electricity_consumption_calculator/features/appliances/domain/entities/appliance_category.dart';
import 'package:electricity_consumption_calculator/features/appliances/presentation/widgets/appliance_card.dart';
import 'package:electricity_consumption_calculator/features/auth/presentation/widgets/welcome_login_form_card.dart';
import 'package:electricity_consumption_calculator/features/budget/domain/entities/budget_end_of_cycle_projection.dart';
import 'package:electricity_consumption_calculator/features/budget/presentation/widgets/budget_management_header.dart';
import 'package:electricity_consumption_calculator/features/budget/presentation/widgets/budget_projection_card.dart';
import 'package:electricity_consumption_calculator/features/bill_breakdown/presentation/widgets/bill_breakdown_header.dart';
import 'package:electricity_consumption_calculator/features/onboarding/presentation/onboarding_status_dot.dart';
import 'package:electricity_consumption_calculator/features/onboarding/presentation/onboarding_step_indicator.dart';
import 'package:electricity_consumption_calculator/features/readings/domain/entities/reading_history_overview.dart';
import 'package:electricity_consumption_calculator/features/readings/presentation/widgets/reading_history_overview_card.dart';
import 'package:electricity_consumption_calculator/features/settings/domain/entities/settings_dashboard_data.dart';
import 'package:electricity_consumption_calculator/features/settings/presentation/widgets/settings_notifications_section.dart';
import 'package:electricity_consumption_calculator/features/settings/presentation/widgets/settings_profile_card.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('analytics tariff uses a charcoal card with selective mint accents', (
      tester,
      ) async {
    await _pumpDark(
      tester,
          (context, l10n) => AnalyticsTariffStatusCard(
        l10n: l10n,
        summary: const AnalyticsSummary(
          tariffTierNumber: 4,
          consumptionStatus: AnalyticsConsumptionStatus.stable,
          estimatedBalanceEgp: 446.55,
          dailyAverageKwh: 11.4,
          dailyCostEgp: 16.2,
          efficiencyScore: 84,
          efficiencyRating: AnalyticsEfficiencyRating.veryGood,
        ),
      ),
    );

    final context = tester.element(find.byType(AnalyticsTariffStatusCard));
    final l10n = AppLocalizations.of(context)!;
    final palette = AppColorPalette.dark;
    final cardSurface = tester.widget<DecoratedBox>(
      find
          .descendant(
        of: find.byType(AnalyticsTariffStatusCard),
        matching: find.byWidgetPredicate(
              (widget) =>
          widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).color == palette.primaryContainer,
        ),
      )
          .first,
    );
    expect((cardSurface.decoration as BoxDecoration).color, palette.primaryContainer);
    expect(
      tester.widget<Text>(find.text(l10n.analyticsCurrentTier)).style?.color,
      palette.onSurfaceVariant,
    );
    expect(
      tester.widget<Text>(find.text(l10n.analyticsEstimatedBalance)).style?.color,
      palette.onSurfaceVariant,
    );
    final estimatedBalance = tester.widget<RichText>(
      find.byWidgetPredicate(
            (widget) => widget is RichText && widget.text.toPlainText().contains('446.55'),
      ),
    );
    expect(
      (estimatedBalance.text as TextSpan).style?.color,
      palette.primary,
    );
  });

  testWidgets('analytics tariff keeps its existing Light Theme foregrounds', (
      tester,
      ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) => Scaffold(
            body: AnalyticsTariffStatusCard(
              l10n: AppLocalizations.of(context)!,
              summary: const AnalyticsSummary(
                tariffTierNumber: 4,
                consumptionStatus: AnalyticsConsumptionStatus.stable,
                estimatedBalanceEgp: 446.55,
                dailyAverageKwh: 11.4,
                dailyCostEgp: 16.2,
                efficiencyScore: 84,
                efficiencyRating: AnalyticsEfficiencyRating.veryGood,
              ),
            ),
          ),
        ),
      ),
    );

    final context = tester.element(find.byType(AnalyticsTariffStatusCard));
    final l10n = AppLocalizations.of(context)!;
    expect(
      tester.widget<Text>(find.text(l10n.analyticsCurrentTier)).style?.color,
      AppColorPalette.light.onPrimaryContainer,
    );
    expect(
      tester.widget<Text>(find.text(l10n.analyticsEstimatedBalance)).style?.color,
      AppColorPalette.light.onPrimaryContainer,
    );
  });

  testWidgets('analytics appliance colors are distinct in Dark Theme', (
      tester,
      ) async {
    late List<Color> colors;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) {
            colors = [
              for (final type in AnalyticsApplianceType.values)
                AnalyticsApplianceStyle.chartColor(context, type),
            ];
            return const SizedBox();
          },
        ),
      ),
    );

    expect(colors.toSet(), hasLength(5));
    expect(
      AnalyticsApplianceStyle.iconForeground(
        tester.element(find.byType(SizedBox)),
        AnalyticsApplianceType.livingRoomAirConditioner,
      ),
      AppColorPalette.dark.onPrimaryContainer,
    );
  });

  testWidgets('analytics peak bar and value remain prominent in Dark Theme', (
      tester,
      ) async {
    await _pumpDark(
      tester,
          (context, l10n) => AnalyticsConsumptionChart(
        l10n: l10n,
        dailyPoints: const [
          DailyConsumptionPoint(
            weekday: AnalyticsWeekday.monday,
            consumptionKwh: 16.8,
            band: AnalyticsConsumptionBand.peak,
          ),
        ],
      ),
    );

    final bar = tester.widget<Container>(
      find.byKey(const ValueKey('analytics-chart-bar-monday')),
    );
    expect((bar.decoration! as BoxDecoration).color, AppColorPalette.dark.primary);
    expect(tester.widget<Text>(find.text('16.8')).style?.color, AppColorPalette.dark.onPrimary);
  });

  testWidgets('dark onboarding indicators, icon buttons, and input use mint roles', (
      tester,
      ) async {
    late InputDecoration decoration;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Column(
            children: [
              const OnboardingStatusDot(),
              const OnboardingStepIndicator(active: true),
              AppIconButton(
                icon: const Icon(Icons.help_outline),
                tooltip: 'Help',
                onPressed: () {},
              ),
              Builder(
                builder: (context) {
                  decoration = AppInputDecoration.build(context, hintText: 'Hint');
                  return TextField(decoration: decoration);
                },
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      (tester
          .widget<Container>(
        find.descendant(
          of: find.byType(OnboardingStatusDot),
          matching: find.byType(Container),
        ),
      )
          .decoration!
      as BoxDecoration)
          .color,
      AppColorPalette.dark.primary,
    );
    expect(
      (tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration!
      as BoxDecoration)
          .color,
      AppColorPalette.dark.primary,
    );
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).style?.foregroundColor?.resolve({}),
      AppColorPalette.dark.primary,
    );
    expect(decoration.hintStyle?.color, AppColorPalette.dark.onSurfaceVariant);
    expect(
      (decoration.focusedBorder! as OutlineInputBorder).borderSide.color,
      AppColorPalette.dark.primary,
    );
  });

  testWidgets('budget icons use readable foregrounds on primary containers', (
      tester,
      ) async {
    await _pumpDark(
      tester,
          (context, l10n) => Column(
        children: [
          BudgetManagementHeader(l10n: l10n, onBackPressed: () {}),
          BudgetProjectionCard(
            l10n: l10n,
            projection: const BudgetEndOfCycleProjection(
              estimatedCostEgp: 540,
              isWithinBudget: true,
              estimatedSurplusEgp: 60,
            ),
          ),
        ],
      ),
    );

    expect(
      tester.widget<Icon>(find.byIcon(Icons.account_balance_wallet)).color,
      AppColorPalette.dark.onPrimaryContainer,
    );
    expect(
      tester.widget<Icon>(find.byIcon(Icons.trending_up)).color,
      AppColorPalette.dark.onPrimaryContainer,
    );
  });

  testWidgets('Bill Breakdown header actions use mint icon contrast in Dark Theme', (
      tester,
      ) async {
    await _pumpDark(
      tester,
          (context, l10n) => BillBreakdownHeader(
        l10n: l10n,
        onBackPressed: () {},
        onPdfPressed: () {},
        onSharePressed: () {},
      ),
    );

    final buttons = tester.widgetList<IconButton>(find.byType(IconButton));
    expect(buttons, hasLength(3));
    for (final button in buttons) {
      expect(button.style?.foregroundColor?.resolve({}), AppColorPalette.dark.primary);
    }
  });

  testWidgets('dark selected checkbox and notification switches use mint', (
      tester,
      ) async {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    addTearDown(() {
      emailController.dispose();
      passwordController.dispose();
    });

    await _pumpDark(
      tester,
          (context, l10n) => Column(
        children: [
          WelcomeLoginFormCard(
            l10n: l10n,
            emailController: emailController,
            passwordController: passwordController,
            isLoading: false,
            rememberMe: true,
            onRememberMeChanged: (_) {},
            onLoginPressed: () {},
            onGuestPressed: () {},
          ),
          SettingsNotificationsSection(
            l10n: l10n,
            budgetAlertsEnabled: true,
            readingReminderEnabled: true,
            tariffAlertsEnabled: true,
            onBudgetAlertsChanged: (_) {},
            onReadingReminderChanged: (_) {},
            onTariffAlertsChanged: (_) {},
          ),
        ],
      ),
    );

    expect(
      tester.widget<Checkbox>(find.byKey(const ValueKey('welcome-remember-checkbox'))).activeColor,
      AppColorPalette.dark.primary,
    );
    final activeSwitch = tester.widget<Switch>(find.byType(Switch).first);
    expect(activeSwitch.activeTrackColor, AppColorPalette.dark.primary);
    expect(activeSwitch.activeThumbColor, AppColorPalette.dark.onPrimary);
  });

  testWidgets('water-heater caution uses warning colors in Dark Theme', (
      tester,
      ) async {
    await _pumpDark(
      tester,
          (context, l10n) => ApplianceCard(
        l10n: l10n,
        appliance: const Appliance(
          id: 'appliance-water-heater',
          name: 'Water heater',
          category: ApplianceCategory.heating,
          ratedPowerWatts: 1200,
          monthlyConsumptionKwh: 47.8,
          monthlyEstimatedCostEgp: 67.9,
          warningMessage: 'Illustrative warning',
        ),
        onEditPressed: () {},
      ),
    );

    expect(
      tester.widget<Icon>(find.byIcon(Icons.timer_outlined)).color,
      AppColorPalette.dark.warning,
    );
    final warningTexts = tester.widgetList<Text>(
      find.text(
        AppLocalizations.of(
          tester.element(find.byType(ApplianceCard)),
        )!.appliancesWaterHeaterWarning,
      ),
    );
    expect(warningTexts, isNotEmpty);
    expect(warningTexts.every((text) => text.style?.color == AppColorPalette.dark.warning), isTrue);
  });

  testWidgets('settings avatar and reading-history month contrast on mint', (
      tester,
      ) async {
    await _pumpDark(
      tester,
          (context, l10n) => Column(
        children: [
          SettingsProfileCard(
            l10n: l10n,
            data: const SettingsDashboardData(
              profileInitials: 'EA',
              profileName: 'Example Account',
              profileEmail: 'example@example.com',
              isProfileVerified: false,
              defaultMeterNumber: '12345',
              isDefaultMeterActive: true,
              tariffEffectivePeriod: 'October 2023',
              activeTariffTier: 4,
              appVersion: '1.0.0',
            ),
          ),
          ReadingHistoryOverviewCard(
            l10n: l10n,
            overview: ReadingHistoryOverview(
              activeMeterNumber: '12345',
              totalReadingCount: 14,
              isAutomaticallyUpdated: false,
              recommendedReadingDate: DateTime(2023, 10, 15),
              daysRemaining: 5,
            ),
          ),
        ],
      ),
    );

    final initials = tester.widget<Text>(find.text('EA'));
    expect(initials.style?.color, AppColorPalette.dark.onPrimaryContainer);
    final l10n = AppLocalizations.of(tester.element(find.byType(ReadingHistoryOverviewCard)))!;
    expect(
      tester.widget<Text>(find.text(l10n.readingHistoryMonthOctober)).style?.color,
      AppColorPalette.dark.onPrimary,
    );
  });
}

Future<void> _pumpDark(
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
}