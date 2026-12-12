import 'package:electricity_consumption_calculator/features/budget/domain/entities/budget_settings.dart';
import 'package:electricity_consumption_calculator/features/budget/domain/entities/monthly_budget.dart';
import 'package:electricity_consumption_calculator/features/budget/domain/repositories/budget_repository.dart';
import 'package:electricity_consumption_calculator/features/budget/presentation/controllers/budget_management_controller.dart';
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
import 'package:get/get.dart';
import 'package:electricity_consumption_calculator/features/budget/data/datasources/budget_demo_data_source.dart';
import 'package:electricity_consumption_calculator/core/widgets/buttons/app_icon_button.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('starts in the warning scenario using provider values', (
    tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const Locale('ar', 'EG')));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('budget-management-screen'))),
    )!;
    final selector = tester.widget<BudgetOptimizationModeSelector>(
      find.byType(BudgetOptimizationModeSelector),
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

    expect(selector.selectedMode, BudgetOptimizationMode.full);
    expect(card.scenario.metrics.spentEgp, 485.50);
    expect(find.text(l10n.budgetStatusMessageWarning), findsOneWidget);
    expect(find.text(l10n.budgetConsumedPercent(81)), findsOneWidget);
    expect(find.text(l10n.budgetWarningThreshold('480.00')), findsOneWidget);
    expect(find.text(l10n.budgetAmountWithCurrency('600.00')), findsOneWidget);
    expect(find.text(l10n.budgetMetricCap), findsOneWidget);
    expect(find.text(l10n.budgetMetricCurrentEstimate), findsOneWidget);
    expect(find.text(l10n.budgetMetricAvailable), findsOneWidget);
    expect(metrics.budgetCapEgp, 600);
    expect(
      find.text(l10n.budgetDailyNoteWarning(5)),
      findsOneWidget,
    );
    expect(find.byType(BudgetSpendingNote), findsOneWidget);
    expect(projection.projection.estimatedCostEgp, greaterThanOrEqualTo(0));
    expect(find.text(l10n.budgetProjectionTitle), findsOneWidget);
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

  testWidgets('switches optimization modes across Eco, Balanced, and Full', (
    tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const Locale('en', 'US')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Eco (80%)'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<BudgetOptimizationModeSelector>(
            find.byType(BudgetOptimizationModeSelector),
          )
          .selectedMode,
      BudgetOptimizationMode.eco,
    );

    await tester.tap(find.text('Balanced (95%)'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<BudgetOptimizationModeSelector>(
            find.byType(BudgetOptimizationModeSelector),
          )
          .selectedMode,
      BudgetOptimizationMode.balanced,
    );

    await tester.tap(find.text('Full (100%)'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<BudgetOptimizationModeSelector>(
            find.byType(BudgetOptimizationModeSelector),
          )
          .selectedMode,
      BudgetOptimizationMode.full,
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
    expect(find.byType(BudgetOptimizationModeSelector), findsOneWidget);
    expect(find.byType(BudgetStatusCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cap controls update cap and recalculate optimization metrics', (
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
    expect(metrics.availableAmountEgp, greaterThanOrEqualTo(0));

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

    final saveButton = find.byKey(const ValueKey('budget-settings-save'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(find.text('Budget settings saved'), findsOneWidget);
  });
}

Widget _localizedApp(Locale locale, {MonthlyBudget? budget}) {
  Get.reset();
  if (budget != null) {
    BudgetManagementBinding(
      repository: _StaticBudgetRepository(budget),
    ).dependencies();
  }
  return ProviderScope(
    key: ValueKey('budget-provider-scope-${budget?.initialBudgetCapEgp ?? 'default'}'),
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: BudgetManagementScreen(
        key: ValueKey('budget-management-${budget?.initialBudgetCapEgp ?? 'default'}'),
      ),
    ),
  );
}

class _StaticBudgetRepository implements BudgetRepository {
  const _StaticBudgetRepository(this._budget);

  final MonthlyBudget _budget;

  @override
  Future<MonthlyBudget> getMonthlyBudget() async => _budget;
}
