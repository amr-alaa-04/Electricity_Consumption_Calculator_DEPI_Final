import 'package:electricity_consumption_calculator/features/budget/domain/entities/budget_status_scenario.dart';
import 'package:electricity_consumption_calculator/features/budget/domain/entities/budget_settings.dart';
import 'package:electricity_consumption_calculator/features/budget/domain/entities/monthly_budget.dart';
import 'package:electricity_consumption_calculator/features/budget/presentation/widgets/budget_household_savings_tip_card.dart';
import 'package:electricity_consumption_calculator/features/budget/presentation/budget_management_screen.dart';
import 'package:electricity_consumption_calculator/features/budget/presentation/widgets/budget_management_header.dart';
import 'package:electricity_consumption_calculator/features/budget/presentation/widgets/budget_metrics_card.dart';
import 'package:electricity_consumption_calculator/features/budget/presentation/widgets/budget_projection_card.dart';
import 'package:electricity_consumption_calculator/features/budget/presentation/widgets/budget_settings_section.dart';
import 'package:electricity_consumption_calculator/features/budget/presentation/widgets/budget_scenario_selector.dart';
import 'package:electricity_consumption_calculator/features/budget/presentation/widgets/budget_spending_note.dart';
import 'package:electricity_consumption_calculator/features/budget/presentation/widgets/budget_status_card.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:electricity_consumption_calculator/features/budget/data/datasources/budget_demo_data_source.dart';
import 'package:electricity_consumption_calculator/features/budget/budget_providers.dart';
import 'package:electricity_consumption_calculator/core/widgets/buttons/app_icon_button.dart';

void main() {
  testWidgets('starts in the warning scenario using provider values', (
    tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const Locale('ar', 'EG')));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('budget-management-screen'))),
    )!;
    final selector = tester.widget<BudgetScenarioSelector>(
      find.byType(BudgetScenarioSelector),
    );
    final card = tester.widget<BudgetStatusCard>(
      find.byType(BudgetStatusCard),
    );
    final metrics = tester.widget<BudgetMetricsCard>(
      find.byType(BudgetMetricsCard),
    );
    final projection = tester.widget<BudgetProjectionCard>(
      find.byType(BudgetProjectionCard),
    );

    expect(selector.selectedStatus, BudgetStatus.warning);
    expect(card.scenario.metrics.spentEgp, 485.50);
    expect(find.text(l10n.budgetScenarioWarning), findsOneWidget);
    expect(find.text(l10n.budgetStatusMessageWarning), findsOneWidget);
    expect(find.text(l10n.budgetConsumedPercent(81)), findsOneWidget);
    expect(find.text(l10n.budgetWarningThreshold('480.00')), findsOneWidget);
    expect(find.text(l10n.budgetAmountWithCurrency('600.00')), findsOneWidget);
    expect(find.text(l10n.budgetMetricCap), findsOneWidget);
    expect(find.text(l10n.budgetMetricCurrentEstimate), findsOneWidget);
    expect(find.text(l10n.budgetMetricAvailable), findsOneWidget);
    expect(metrics.metrics.spentEgp, 485.50);
    expect(metrics.metrics.remainingBudgetEgp, 114.50);
    expect(
      find.text(l10n.budgetDailyNoteWarning(5)),
      findsOneWidget,
    );
    expect(find.byType(BudgetSpendingNote), findsOneWidget);
    expect(projection.projection.estimatedCostEgp, 520);
    expect(projection.projection.estimatedSurplusEgp, 80);
    expect(find.text(l10n.budgetProjectionTitle), findsOneWidget);
    expect(find.text(l10n.budgetProjectionSafeBadge), findsOneWidget);
    expect(
      find.textContaining(l10n.budgetAmountWithCurrency('520.00')),
      findsOneWidget,
    );
    expect(
      find.text(l10n.budgetProjectionSurplus('80.00')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('household savings tip displays provider content in Arabic', (
    tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const Locale('ar', 'EG')));
    await tester.pumpAndSettle();

    final title = find.text('نصيحة ترشيد ذكية لدورتك');
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(title))!;
    final tipCard = tester.widget<BudgetHouseholdSavingsTipCard>(
      find.byType(BudgetHouseholdSavingsTipCard),
    );
    expect(tipCard.tip.dailyReductionHours, 1);
    expect(tipCard.tip.estimatedMonthlySavingsEgp, 65);
    expect(find.text(l10n.budgetHouseholdTipTitle), findsOneWidget);
    expect(
      find.text(
        l10n.budgetHouseholdTipBody(
          '${l10n.budgetHouseholdTipWaterHeater}${l10n.budgetHouseholdTipAnd}'
          '${l10n.budgetHouseholdTipAirConditioner}',
          1,
          l10n.budgetAmountWithCurrency('65.00'),
        ),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('household savings tip displays provider content in English', (
    tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const Locale('en', 'US')));
    await tester.pumpAndSettle();

    final title = find.text('Smart savings tip for your cycle');
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(title))!;
    expect(
      find.text(
        l10n.budgetHouseholdTipBody(
          'water heater and air conditioner',
          1,
          l10n.budgetAmountWithCurrency('65.00'),
        ),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('switches the status card across all supplied scenarios', (
    tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const Locale('en', 'US')));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('budget-management-screen'))),
    )!;

    await tester.tap(find.text(l10n.budgetScenarioNormal));
    await tester.pumpAndSettle();
    expect(
      tester.widget<BudgetScenarioSelector>(find.byType(BudgetScenarioSelector)).selectedStatus,
      BudgetStatus.normal,
    );
    expect(find.text(l10n.budgetConsumedPercent(55)), findsOneWidget);
    expect(find.text(l10n.budgetStatusMessageNormal), findsOneWidget);
    expect(
      tester
          .widget<BudgetStatusCard>(find.byType(BudgetStatusCard))
          .scenario
          .metrics
          .remainingBudgetEgp,
      270,
    );
    expect(find.text(l10n.budgetDailyNoteNormal), findsOneWidget);

    await tester.tap(find.text(l10n.budgetScenarioCritical));
    await tester.pumpAndSettle();
    expect(
      tester.widget<BudgetScenarioSelector>(find.byType(BudgetScenarioSelector)).selectedStatus,
      BudgetStatus.critical,
    );
    expect(find.text(l10n.budgetConsumedPercent(108)), findsOneWidget);
    expect(find.text(l10n.budgetStatusMessageCritical), findsOneWidget);
    expect(
      tester
          .widget<BudgetStatusCard>(find.byType(BudgetStatusCard))
          .scenario
          .metrics
          .amountOverBudgetEgp,
      45,
    );
    expect(
      find.text(l10n.budgetDailyNoteCritical('45.00')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byKey(const ValueKey('budget-status-progress')),
          )
          .value,
      1,
    );

    await tester.tap(find.text(l10n.budgetScenarioWarning));
    await tester.pumpAndSettle();
    expect(
      tester.widget<BudgetScenarioSelector>(find.byType(BudgetScenarioSelector)).selectedStatus,
      BudgetStatus.warning,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('header information action provides only placeholder feedback', (
    tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const Locale('en', 'US')));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('budget-management-screen'))),
    )!;
    await tester.tap(find.byTooltip(l10n.budgetInfoTooltip));
    await tester.pump();

    expect(find.text(l10n.budgetInfoUnavailable), findsOneWidget);
  });

  testWidgets('top section fits a narrow Arabic RTL viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_localizedApp(const Locale('ar', 'EG')));
    await tester.pumpAndSettle();

    expect(find.byType(BudgetManagementHeader), findsOneWidget);
    expect(find.byType(BudgetScenarioSelector), findsOneWidget);
    expect(find.byType(BudgetStatusCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cap controls update cap and available amount without rewriting scenario values', (
    tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const Locale('en', 'US')));
    await tester.pumpAndSettle();

    final increment = find.byKey(const ValueKey('budget-cap-increment'));
    await tester.ensureVisible(increment);
    await tester.tap(increment);
    await tester.pumpAndSettle();

    expect(find.text('610'), findsOneWidget);
    expect(
      tester
          .widget<BudgetStatusCard>(find.byType(BudgetStatusCard))
          .scenario
          .metrics
          .percentageConsumed,
      81,
    );
    var metrics = tester.widget<BudgetMetricsCard>(find.byType(BudgetMetricsCard));
    expect(metrics.budgetCapEgp, 610);
    expect(metrics.availableAmountEgp, 124.5);
    expect(metrics.isOverBudget, isFalse);
    expect(
      tester
          .widget<BudgetProjectionCard>(find.byType(BudgetProjectionCard))
          .projection
          .estimatedCostEgp,
      520,
    );

    final decrement = find.byKey(const ValueKey('budget-cap-decrement'));
    await tester.ensureVisible(decrement);
    await tester.tap(decrement);
    await tester.pumpAndSettle();
    expect(find.text('600'), findsOneWidget);

    final preset = find.byKey(const ValueKey('budget-cap-preset-400'));
    await tester.ensureVisible(preset);
    await tester.tap(preset);
    await tester.pumpAndSettle();
    metrics = tester.widget<BudgetMetricsCard>(find.byType(BudgetMetricsCard));
    expect(metrics.budgetCapEgp, 400);
    expect(metrics.availableAmountEgp, 85.5);
    expect(metrics.isOverBudget, isTrue);
  });

  testWidgets('cap controls disable decrement and increment at configured limits', (
    tester,
  ) async {
    final base = await const BudgetDemoDataSource().getMonthlyBudget();

    Future<void> expectLimit(double cap, {required bool decrementEnabled}) async {
      final budget = MonthlyBudget(
        initialBudgetCapEgp: cap,
        initialStatus: base.initialStatus,
        scenarios: base.scenarios,
        settings: base.settings,
        endOfCycleProjection: base.endOfCycleProjection,
        householdSavingsTip: base.householdSavingsTip,
      );
      await tester.pumpWidget(_localizedApp(const Locale('en', 'US'), budget: budget));
      await tester.pumpAndSettle();

      final decrement = tester.widget<AppIconButton>(
        find.byKey(const ValueKey('budget-cap-decrement')),
      );
      final increment = tester.widget<AppIconButton>(
        find.byKey(const ValueKey('budget-cap-increment')),
      );
      final currentCap = tester
          .widget<BudgetSettingsSection>(find.byType(BudgetSettingsSection))
          .selectedCapEgp;
      expect(
        decrement.onPressed != null,
        decrementEnabled,
        reason: 'Current cap: $currentCap',
      );
      expect(increment.onPressed != null, cap < base.settings.maximumCapEgp);
    }

    await expectLimit(100, decrementEnabled: false);
    await expectLimit(5000, decrementEnabled: true);
  });

  testWidgets('billing cycle selection updates locally', (tester) async {
    await tester.pumpWidget(_localizedApp(const Locale('ar', 'EG')));
    await tester.pumpAndSettle();

    var section = tester.widget<BudgetSettingsSection>(
      find.byType(BudgetSettingsSection),
    );
    expect(section.selectedBillingCycleStartDay, 1);

    final fifteenthOption = find.byKey(const ValueKey('budget-cycle-day-15'));
    await tester.ensureVisible(fifteenthOption);
    await tester.tap(fifteenthOption);
    await tester.pumpAndSettle();

    section = tester.widget<BudgetSettingsSection>(
      find.byType(BudgetSettingsSection),
    );
    expect(section.selectedBillingCycleStartDay, 15);
    expect(tester.takeException(), isNull);
  });

  testWidgets('alert switches toggle independently and save feedback is temporary', (
    tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const Locale('en', 'US')));
    await tester.pumpAndSettle();

    var section = tester.widget<BudgetSettingsSection>(
      find.byType(BudgetSettingsSection),
    );
    expect(section.enabledAlerts[BudgetAlertThreshold.preventive80], isTrue);
    expect(section.enabledAlerts[BudgetAlertThreshold.breach100], isTrue);

    final warningAlert = find.byKey(const ValueKey('budget-alert-preventive80'));
    await tester.ensureVisible(warningAlert);
    await tester.tap(warningAlert);
    await tester.pumpAndSettle();
    section = tester.widget<BudgetSettingsSection>(
      find.byType(BudgetSettingsSection),
    );
    expect(section.enabledAlerts[BudgetAlertThreshold.preventive80], isFalse);
    expect(section.enabledAlerts[BudgetAlertThreshold.breach100], isTrue);

    final breachAlert = find.byKey(const ValueKey('budget-alert-breach100'));
    await tester.ensureVisible(breachAlert);
    await tester.tap(breachAlert);
    await tester.pumpAndSettle();
    section = tester.widget<BudgetSettingsSection>(
      find.byType(BudgetSettingsSection),
    );
    expect(section.enabledAlerts[BudgetAlertThreshold.preventive80], isFalse);
    expect(section.enabledAlerts[BudgetAlertThreshold.breach100], isFalse);

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('budget-management-screen'))),
    )!;
    final saveButton = find.byKey(const ValueKey('budget-settings-save'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pump();
    expect(find.text(l10n.budgetPreviewSettingsUpdated), findsOneWidget);
  });
}

Widget _localizedApp(Locale locale, {MonthlyBudget? budget}) => ProviderScope(
  key: ValueKey('budget-provider-scope-${budget?.initialBudgetCapEgp ?? 'default'}'),
  overrides: budget == null
      ? const []
      : [monthlyBudgetProvider.overrideWith((ref) async => budget)],
  child: MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: BudgetManagementScreen(
      key: ValueKey('budget-management-${budget?.initialBudgetCapEgp ?? 'default'}'),
    ),
  ),
);
