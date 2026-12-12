import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_navigation.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import '../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../appliances/presentation/controllers/appliances_controller.dart';
import '../domain/entities/budget_spending_metrics.dart';
import '../services/exact_energy_optimizer_service.dart';
import 'controllers/budget_management_controller.dart';
import 'widgets/budget_management_header.dart';
import 'widgets/budget_metrics_card.dart';
import 'widgets/budget_projection_card.dart';
import 'widgets/budget_scenario_selector.dart';
import 'widgets/budget_settings_section.dart';
import 'widgets/budget_spending_note.dart';
import 'widgets/budget_status_card.dart';
import 'widgets/budget_household_savings_tip_card.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class BudgetManagementScreen extends StatelessWidget {
  const BudgetManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<BudgetManagementController>()) {
      BudgetManagementBinding().dependencies();
    }
    if (!Get.isRegistered<AppliancesController>()) {
      AppliancesBinding().dependencies();
    }
    final controller = Get.find<BudgetManagementController>();
    final appliancesController = Get.find<AppliancesController>();
    if (!controller.isBoundToAppliances(appliancesController)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!controller.isClosed) {
          controller.bindAppliances(appliancesController);
        }
      });
    }
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      key: const ValueKey('budget-management-screen'),
      backgroundColor: AppColorPalette.of(context).surfaceContainerLow,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ColoredBox(
              color: AppColorPalette.of(context).surfaceContainerLowest,
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                final monthlyBudget = controller.monthlyBudget.value;
                if (controller.hasError.value || monthlyBudget == null) {
                  return Center(child: Text(l10n.budgetLoadError));
                }

                final settings = monthlyBudget.settings;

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
                      Obx(
                        () => BudgetOptimizationModeSelector(
                          selectedMode: controller.optimizationMode.value,
                          onSelected: controller.selectOptimizationMode,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.medium),
                      Obx(
                        () => BudgetStatusCard(
                          l10n: l10n,
                          scenario: controller.selectedScenario,
                          budgetCapEgp: controller.effectiveCap,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.medium),
                      Obx(() {
                        final opt = controller.optimizationResult.value;
                        final cap = controller.effectiveCap;
                        if (opt != null) {
                          final projected = opt.projectedBillEgp;
                          final remaining = cap - projected;
                          final pct = cap > 0 ? ((projected / cap) * 100).round() : 0;
                          return BudgetMetricsCard(
                            l10n: l10n,
                            metrics: BudgetSpendingMetrics(
                              budgetCapEgp: cap,
                              warningThresholdEgp: cap * 0.8,
                              spentEgp: projected,
                              percentageConsumed: pct,
                              remainingBudgetEgp: remaining >= 0 ? remaining : null,
                              amountOverBudgetEgp: remaining < 0 ? -remaining : null,
                            ),
                            budgetCapEgp: cap,
                            availableAmountEgp: remaining.abs(),
                            isOverBudget: projected > cap,
                          );
                        }
                        final remaining = controller.remainingForScenario;
                        return BudgetMetricsCard(
                          l10n: l10n,
                          metrics: controller.selectedScenario.metrics,
                          budgetCapEgp: cap,
                          availableAmountEgp: remaining.abs(),
                          isOverBudget: remaining < 0,
                        );
                      }),
                      const SizedBox(height: AppSpacing.small),
                      _OrAllocationSummaryCard(controller: controller),
                      const SizedBox(height: AppSpacing.small),
                      Obx(
                        () => BudgetSpendingNote(
                          l10n: l10n,
                          scenario: controller.selectedScenario,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.medium),
                      Obx(
                        () => BudgetProjectionCard(
                          l10n: l10n,
                          projection: controller.liveProjection,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.large),
                      Obx(
                        () => BudgetSettingsSection(
                          l10n: l10n,
                          settings: settings,
                          selectedCapEgp: controller.effectiveCap,
                          selectedBillingCycleStartDay: controller.effectiveCycleDay,
                          enabledAlerts: controller.effectiveAlerts,
                          onCapChanged: controller.updateCap,
                          onBillingCycleStartDayChanged:
                              controller.updateBillingCycleStartDay,
                          onAlertChanged: controller.updateAlert,
                          onSavePressed: () async {
                            final saved = await controller.saveBudgetSettings();
                            if (!context.mounted) return;
                            final isArabic =
                                Localizations.localeOf(context).languageCode == 'ar';
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    saved
                                        ? (isArabic
                                              ? 'تم حفظ إعدادات الميزانية'
                                              : 'Budget settings saved')
                                        : (isArabic
                                              ? 'تعذر حفظ الإعدادات، تم التراجع'
                                              : 'Failed to save settings; changes reverted'),
                                  ),
                                ),
                              );
                          },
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
              }),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: AppBottomNavigationBar.primary(context, currentIndex: 3),
        ),
      ),
    );
  }
}

class _OrAllocationSummaryCard extends StatelessWidget {
  const _OrAllocationSummaryCard({required this.controller});

  final BudgetManagementController controller;

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return AppSurfaceCard(
      key: const ValueKey('budget-or-allocation-card'),
      padding: const EdgeInsets.all(AppSpacing.medium),
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
      elevation: 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? 'التوزيع الذكي للأجهزة' : 'Smart Appliance Allocation',
                      style: AppTypography.textTheme.titleMedium?.copyWith(
                        color: palette.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Obx(
                      () => Text(
                        '${controller.maxAllowedKwh.value.toStringAsFixed(1)} kWh max',
                        style: AppTypography.textTheme.labelSmall?.copyWith(
                          color: palette.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Obx(
                () => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.isAutoSmartMode.value
                          ? (isArabic ? 'ذكي' : 'Smart')
                          : (isArabic ? 'يدوي' : 'Manual'),
                      style: AppTypography.textTheme.labelSmall?.copyWith(
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                    Switch.adaptive(
                      value: controller.isAutoSmartMode.value,
                      onChanged: controller.toggleSmartMode,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.small),
          Obx(() {
            final result = controller.optimizationResult.value;
            return Container(
              padding: const EdgeInsets.all(AppSpacing.small),
              decoration: BoxDecoration(
                color: palette.surfaceContainerLow,
                borderRadius: const BorderRadius.all(AppShapeTokens.small),
              ),
              child: Column(
                children: [
                  _BreakdownLine(
                    label: isArabic ? 'الرسوم الثابتة (خدمة عملاء)' : 'Fixed Utility Fees',
                    value: '${controller.fixedServiceFeeEgp.value.toStringAsFixed(2)} EGP',
                  ),
                  const SizedBox(height: AppSpacing.micro),
                  _BreakdownLine(
                    label: isArabic
                        ? 'ميزانية الاستهلاك المتغير'
                        : 'Variable Appliances Budget',
                    value:
                        '${controller.variableBudgetEgp.value.toStringAsFixed(2)} EGP (${controller.maxAllowedKwh.value.toStringAsFixed(1)} kWh)',
                  ),
                  const SizedBox(height: AppSpacing.micro),
                  _BreakdownLine(
                    label: isArabic ? 'إجمالي الفاتورة المتوقعة' : 'Total Projected Bill',
                    value: result != null
                        ? '${result.projectedBillEgp.toStringAsFixed(2)} / ${controller.effectiveCap.toStringAsFixed(0)} EGP'
                        : '${controller.effectiveCap.toStringAsFixed(2)} EGP',
                    highlight: true,
                  ),
                ],
              ),
            );
          }),
          Obx(() {
            final result = controller.optimizationResult.value;
            if (controller.isOptimizing.value) {
              return const Padding(
                padding: EdgeInsets.only(top: AppSpacing.small),
                child: LinearProgressIndicator(),
              );
            }
            if (result == null || result.allocations.isEmpty) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    isArabic
                        ? 'أضف أجهزة نشطة لعرض اقتراحات ساعات التشغيل الذكية'
                        : 'Add active appliances to generate smart daily hour suggestions',
                    style: AppTypography.textTheme.bodySmall?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.micro),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => context.push('/appliances'),
                      icon: const Icon(Icons.kitchen_outlined, size: 18),
                      label: Text(isArabic ? 'إدارة الأجهزة' : 'Manage Appliances'),
                    ),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.small),
                if (result.essential24x7ExceedsBudget) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.small),
                    decoration: BoxDecoration(
                      color: palette.errorContainer.withValues(alpha: 0.4),
                      borderRadius: const BorderRadius.all(AppShapeTokens.small),
                    ),
                    child: Text(
                      isArabic
                          ? 'تحذير: الأجهزة الأساسية التي تعمل 24/7 تتجاوز حد الميزانية. تظل مقفلة على 24 ساعة/يوم.'
                          : 'Warning: 24/7 essential appliances exceed your budget cap. They remain locked at 24h/day.',
                      style: AppTypography.textTheme.labelSmall?.copyWith(
                        color: palette.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.small),
                ],
                Text(
                  result.isDeficit
                      ? (isArabic
                            ? 'عجز في الميزانية بمقدار ${result.deficitKwh.toStringAsFixed(1)} kWh'
                            : 'Budget deficit: ${result.deficitKwh.toStringAsFixed(1)} kWh short')
                      : (isArabic
                            ? 'المتبقي: ${result.leftoverKwh.toStringAsFixed(1)} kWh'
                            : 'Leftover capacity: ${result.leftoverKwh.toStringAsFixed(1)} kWh'),
                  style: AppTypography.textTheme.labelMedium?.copyWith(
                    color: result.isDeficit ? palette.error : palette.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.small),
                for (final item in result.allocations) ...[
                  _AllocationRow(
                    item: item,
                    projectedBillEgp: result.projectedBillEgp,
                    totalProjectedKwh: result.totalProjectedKwh,
                  ),
                  const SizedBox(height: AppSpacing.micro),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _AllocationRow extends StatelessWidget {
  const _AllocationRow({
    required this.item,
    required this.projectedBillEgp,
    required this.totalProjectedKwh,
  });

  final AllocatedApplianceResult item;
  final double projectedBillEgp;
  final double totalProjectedKwh;

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final estCost = totalProjectedKwh > 0
        ? (item.allocatedKwh / totalProjectedKwh) * projectedBillEgp
        : 0.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.appliance.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.bodySmall?.copyWith(
                  color: palette.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (item.isLocked24x7)
                Text(
                  isArabic ? 'أساسي 24/7 (مقفل)' : '24/7 Essential (Locked)',
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: palette.secondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.small),
        Flexible(
          child: Text(
            '${item.allocatedUnits}h (${item.dailyHours.toStringAsFixed(1)}h/d) • ${item.allocatedKwh.toStringAsFixed(1)} kWh • ${estCost.toStringAsFixed(0)} EGP',
            textAlign: TextAlign.end,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: palette.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _BreakdownLine extends StatelessWidget {
  const _BreakdownLine({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: highlight ? palette.onSurface : palette.onSurfaceVariant,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.small),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: highlight ? palette.primary : palette.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
