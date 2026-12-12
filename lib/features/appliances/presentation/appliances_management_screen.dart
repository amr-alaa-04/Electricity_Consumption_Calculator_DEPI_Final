import 'package:dartx/dartx.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/navigation/app_navigation.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/presentation/widgets/budget_auth_guard.dart';
import '../domain/entities/appliance_dashboard_data.dart';
import '../domain/entities/appliance.dart';
import 'controllers/appliances_controller.dart';
import 'widgets/appliance_card.dart';
import 'widgets/appliance_category_filters.dart';
import 'widgets/appliance_dashboard_summary_card.dart';
import 'widgets/appliance_form_bottom_sheet.dart';
import 'widgets/appliances_management_header.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class AppliancesManagementScreen extends StatelessWidget {
  const AppliancesManagementScreen({super.key});

  Future<void> _openApplianceForm(
    BuildContext context, {
    Appliance? appliance,
  }) async {
    final draft = await ApplianceFormBottomSheet.show(
      context,
      appliance: appliance,
    );
    if (!context.mounted || draft == null) return;
    var saved = true;
    if (Get.isRegistered<AppliancesController>()) {
      saved = await Get.find<AppliancesController>().saveDraft(draft);
    }
    if (!context.mounted) return;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            saved
                ? (isArabic ? 'تم حفظ الجهاز بنجاح' : 'Appliance saved')
                : (isArabic
                      ? 'تعذر حفظ الجهاز، تم التراجع'
                      : 'Failed to save appliance; changes reverted'),
          ),
        ),
      );
  }

  Future<void> _confirmAndDeleteAppliance(
    BuildContext context,
    Appliance appliance,
  ) async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isArabic ? 'حذف الجهاز؟' : 'Delete Appliance?'),
        content: Text(
          isArabic
              ? 'هل أنت متأكد من حذف "${appliance.name}"؟'
              : 'Are you sure you want to delete "${appliance.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(isArabic ? 'حذف' : 'Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    if (Get.isRegistered<AppliancesController>()) {
      final deleted = await Get.find<AppliancesController>()
          .deleteAppliance(appliance.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              deleted
                  ? (isArabic ? 'تم حذف الجهاز' : 'Appliance deleted')
                  : (isArabic
                        ? 'تعذر حذف الجهاز'
                        : 'Failed to delete appliance'),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AppliancesController>()) {
      AppliancesBinding().dependencies();
    }
    final controller = Get.find<AppliancesController>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      key: const ValueKey('appliances-management-screen'),
      backgroundColor: AppColorPalette.of(context).background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              children: [
                AppliancesManagementHeader(
                  l10n: l10n,
                  onBackPressed: () => AppNavigation.popOrGo(context, '/main-home'),
                  onAddPressed: () => _openApplianceForm(context),
                ),
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: AppSpacing.small),
                            Text(l10n.loading),
                          ],
                        ),
                      );
                    }
                    final data = controller.dashboardData.value;
                    if (controller.hasError.value || data == null) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l10n.appliancesLoadError),
                            const SizedBox(height: AppSpacing.small),
                            TextButton.icon(
                              onPressed: controller.loadDashboardData,
                              icon: const Icon(Icons.refresh),
                              label: Text(l10n.retry),
                            ),
                          ],
                        ),
                      );
                    }
                    return _AppliancesContent(
                      l10n: l10n,
                      data: data,
                      onAddPressed: () => _openApplianceForm(context),
                      onEditPressed: (appliance) =>
                          _openApplianceForm(context, appliance: appliance),
                      onDeletePressed: (appliance) =>
                          _confirmAndDeleteAppliance(context, appliance),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: AppBottomNavigationBar.primary(context, currentIndex: 2),
        ),
      ),
    );
  }
}

class _AppliancesContent extends StatelessWidget {
  const _AppliancesContent({
    required this.l10n,
    required this.data,
    required this.onAddPressed,
    required this.onEditPressed,
    required this.onDeletePressed,
  });

  final AppLocalizations l10n;
  final ApplianceDashboardData data;
  final VoidCallback onAddPressed;
  final ValueChanged<Appliance> onEditPressed;
  final ValueChanged<Appliance> onDeletePressed;

  @override
  Widget build(BuildContext context) {
    if (data.appliances.isEmpty) {
      return _EmptyState(l10n: l10n);
    }

    final largestConsumer = _largestConsumerName(
      l10n,
      data.appliances,
      data.summary.largestConsumerApplianceId,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = constraints.maxWidth < 360
            ? AppSpacing.mobileGutter
            : AppSpacing.gutter;
        return CustomScrollView(
          key: const ValueKey('appliances-content-scroll'),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                AppSpacing.small,
                horizontalPadding,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ApplianceDashboardSummaryCard(
                      l10n: l10n,
                      summary: data.summary,
                      largestConsumerName: largestConsumer,
                      onAnalyzePressed: () => BudgetAuthGuard.navigateToBudget(
                        context,
                        push: true,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    ApplianceCategoryFilters(l10n: l10n, appliances: data.appliances),
                    const SizedBox(height: AppSpacing.medium),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              sliver: SliverList.separated(
                itemCount: data.appliances.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.small),
                itemBuilder: (context, index) {
                  final appliance = data.appliances[index];
                  final controller = Get.find<AppliancesController>();
                  return Obx(
                    () => ApplianceCard(
                      l10n: l10n,
                      appliance: appliance,
                      suggestedDailyHours:
                          controller.suggestedDailyHoursByApplianceId[appliance.id],
                      onEditPressed: () => onEditPressed(appliance),
                      onDeletePressed: () => onDeletePressed(appliance),
                    ),
                  );
                },
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                AppSpacing.medium,
                horizontalPadding,
                AppSpacing.large,
              ),
              sliver: SliverToBoxAdapter(
                child: AppButton(
                  key: const ValueKey('appliances-add-cta'),
                  onPressed: onAddPressed,
                  expand: true,
                  leadingIcon: const Icon(Icons.add_circle_outline),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: AppColorPalette.of(context).primary,
                    foregroundColor: AppColorPalette.of(context).onPrimary,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(AppShapeTokens.large),
                    ),
                  ),
                  child: Flexible(
                    child: Text(
                      l10n.appliancesAddButton,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.electrical_services_outlined, size: 40),
          const SizedBox(height: AppSpacing.small),
          Text(
            l10n.appliancesEmptyTitle,
            style: AppTypography.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.micro),
          Text(l10n.appliancesEmptyDescription, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

String _largestConsumerName(
  AppLocalizations l10n,
  List<Appliance> appliances,
  String largestConsumerId,
) {
  final appliance = appliances.firstOrNullWhere((item) => item.id == largestConsumerId);
  if (appliance == null) return '';
  return switch (appliance.id) {
    'appliance-living-room-ac' => l10n.appliancesNameLivingRoomAc,
    'appliance-refrigerator' => l10n.appliancesNameRefrigerator,
    'appliance-water-heater' => l10n.appliancesNameWaterHeater,
    'appliance-washing-machine' => l10n.appliancesNameWashingMachine,
    'appliance-lighting-smart-tvs' => l10n.appliancesNameLightingAndTv,
    _ => appliance.name,
  };
}
