import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigation.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../budget_providers.dart';
import '../data/repositories/synced_budget_repository.dart';
import '../domain/entities/budget_settings.dart';
import '../domain/entities/budget_status_scenario.dart';
import '../domain/entities/monthly_budget.dart';
import 'widgets/budget_household_savings_tip_card.dart';
import 'widgets/budget_management_header.dart';
import 'widgets/budget_metrics_card.dart';
import 'widgets/budget_projection_card.dart';
import 'widgets/budget_scenario_selector.dart';
import 'widgets/budget_settings_section.dart';
import 'widgets/budget_spending_note.dart';
import 'widgets/budget_status_card.dart';

class BudgetManagementScreen extends ConsumerStatefulWidget {
  const BudgetManagementScreen({super.key});

  @override
  ConsumerState<BudgetManagementScreen> createState() =>
      _BudgetManagementScreenState();
}

class _BudgetManagementScreenState
    extends ConsumerState<BudgetManagementScreen> {
  BudgetStatus? _selectedStatus;
  double? _selectedBudgetCapEgp;
  int? _selectedBillingCycleStartDay;
  Map<BudgetAlertThreshold, bool>? _enabledAlerts;
  bool _isSaving = false;

  Future<void> _handleSaveBudget(
      BuildContext context,
      AppLocalizations l10n,
      MonthlyBudget currentBudget, {
        required double selectedCap,
        required BudgetStatus selectedStatus,
        required int selectedCycleDay,
        required Map<BudgetAlertThreshold, bool> alertValues,
      }) async {
    if (_isSaving) return;

    final repo = ref.read(budgetRepositoryProvider);
    final baseSettings = currentBudget.settings;

    final updatedSettings = BudgetSettings(
      minimumCapEgp: baseSettings.minimumCapEgp,
      maximumCapEgp: baseSettings.maximumCapEgp,
      capStepEgp: baseSettings.capStepEgp,
      capPresetsEgp: baseSettings.capPresetsEgp,
      billingCycleStartDay: selectedCycleDay,
      billingCycleStartDayOptions: baseSettings.billingCycleStartDayOptions,
      enabledAlerts: Map<BudgetAlertThreshold, bool>.from(alertValues),
    );

    final updatedBudget = MonthlyBudget(
      initialBudgetCapEgp: selectedCap,
      initialStatus: selectedStatus,
      scenarios: currentBudget.scenarios,
      settings: updatedSettings,
      endOfCycleProjection: currentBudget.endOfCycleProjection,
      householdSavingsTip: currentBudget.householdSavingsTip,
    );

    if (repo is! SyncedBudgetRepository) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.budgetPreviewSettingsUpdated)),
        );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await repo.saveBudget(updatedBudget);
      ref.invalidate(monthlyBudgetProvider);
      if (!context.mounted) return;
      setState(() {
        _selectedBudgetCapEgp = null;
        _selectedBillingCycleStartDay = null;
        _enabledAlerts = null;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Budget settings saved and synced to cloud.'),
          ),
        );
    } on StateError catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(e.message)),
        );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Failed to sync budget: $e')),
        );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final budget = ref.watch(monthlyBudgetProvider);

    return Scaffold(
      key: const ValueKey('budget-management-screen'),
      backgroundColor: AppColorPalette.of(context).surfaceContainerLow,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ColoredBox(
              color: AppColorPalette.of(context).surfaceContainerLowest,
              child: budget.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(child: Text(l10n.budgetLoadError)),
                data: (monthlyBudget) {
                  final selectedStatus =
                      _selectedStatus ?? monthlyBudget.initialStatus;
                  final selectedScenario = monthlyBudget.scenarios.singleWhere(
                        (scenario) => scenario.status == selectedStatus,
                  );
                  final selectedCap = _selectedBudgetCapEgp ??
                      monthlyBudget.initialBudgetCapEgp;
                  final remainingForScenario =
                      selectedCap - selectedScenario.metrics.spentEgp;
                  final settings = monthlyBudget.settings;
                  final selectedCycleDay = _selectedBillingCycleStartDay ??
                      settings.billingCycleStartDay;
                  final alertValues = _enabledAlerts ?? settings.enabledAlerts;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.margin,
                      AppSpacing.small,
                      AppSpacing.margin,
                      AppSpacing.large,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BudgetManagementHeader(
                          l10n: l10n,
                          onBackPressed: () => AppNavigation.popOrGo(
                            context,
                            '/main-home',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.small),
                        BudgetScenarioSelector(
                          l10n: l10n,
                          scenarios: monthlyBudget.scenarios,
                          selectedStatus: selectedStatus,
                          onSelected: (status) => setState(
                                () => _selectedStatus = status,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        BudgetStatusCard(
                          l10n: l10n,
                          scenario: selectedScenario,
                          budgetCapEgp: selectedCap,
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        BudgetMetricsCard(
                          l10n: l10n,
                          metrics: selectedScenario.metrics,
                          budgetCapEgp: selectedCap,
                          availableAmountEgp: remainingForScenario.abs(),
                          isOverBudget: remainingForScenario < 0,
                        ),
                        const SizedBox(height: AppSpacing.small),
                        BudgetSpendingNote(
                          l10n: l10n,
                          scenario: selectedScenario,
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        BudgetProjectionCard(
                          l10n: l10n,
                          projection: monthlyBudget.endOfCycleProjection,
                        ),
                        const SizedBox(height: AppSpacing.large),
                        BudgetSettingsSection(
                          l10n: l10n,
                          settings: settings,
                          selectedCapEgp: selectedCap,
                          selectedBillingCycleStartDay: selectedCycleDay,
                          enabledAlerts: alertValues,
                          onCapChanged: (value) => setState(
                                () => _selectedBudgetCapEgp = value,
                          ),
                          onBillingCycleStartDayChanged: (day) => setState(
                                () => _selectedBillingCycleStartDay = day,
                          ),
                          onAlertChanged: (threshold, enabled) => setState(() {
                            _enabledAlerts = {
                              ...alertValues,
                              threshold: enabled,
                            };
                          }),
                          onSavePressed: () => _handleSaveBudget(
                            context,
                            l10n,
                            monthlyBudget,
                            selectedCap: selectedCap,
                            selectedStatus: selectedStatus,
                            selectedCycleDay: selectedCycleDay,
                            alertValues: alertValues,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        BudgetHouseholdSavingsTipCard(
                          l10n: l10n,
                          tip: monthlyBudget.householdSavingsTip,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}