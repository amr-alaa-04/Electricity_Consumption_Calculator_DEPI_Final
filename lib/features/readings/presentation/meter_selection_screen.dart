import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/active_meter_controller.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/entities/meter_entity.dart';
import '../../../core/theme/app_color_palette.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/surfaces/app_surface_card.dart';
import '../../analytics/presentation/controllers/analytics_controller.dart';
import '../../appliances/presentation/controllers/appliances_controller.dart';
import '../../budget/presentation/controllers/budget_management_controller.dart';
import 'controllers/reading_history_controller.dart';
import 'controllers/readings_controller.dart';
import 'widgets/meter_setup_form_sheet.dart';

/// Post-login meter selection screen when at least one meter already exists.
class MeterSelectionScreen extends StatefulWidget {
  const MeterSelectionScreen({super.key});

  @override
  State<MeterSelectionScreen> createState() => _MeterSelectionScreenState();
}

class _MeterSelectionScreenState extends State<MeterSelectionScreen> {
  List<MeterEntity> _meters = const [];
  bool _isLoading = true;
  bool _isActivating = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadMeters());
  }

  Future<void> _loadMeters() async {
    if (!Get.isRegistered<AppDatabase>()) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    try {
      final list = await Get.find<AppDatabase>().meterDao.getAllMeters();
      if (!mounted) return;
      setState(() {
        _meters = list;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _refreshDependentControllers() async {
    if (Get.isRegistered<ActiveMeterController>()) {
      await Get.find<ActiveMeterController>().refreshMeter();
    }
    if (Get.isRegistered<ReadingsController>()) {
      unawaited(Get.find<ReadingsController>().refreshActiveMeter());
    } else {
      if (Get.isRegistered<ReadingHistoryController>()) {
        unawaited(Get.find<ReadingHistoryController>().refreshForActiveMeter());
      }
      if (Get.isRegistered<AppliancesController>()) {
        unawaited(Get.find<AppliancesController>().refreshForActiveMeter());
      }
      if (Get.isRegistered<AnalyticsController>()) {
        unawaited(Get.find<AnalyticsController>().loadDashboardData());
      }
      if (Get.isRegistered<BudgetManagementController>()) {
        unawaited(Get.find<BudgetManagementController>().loadBudget());
      }
    }
  }

  Future<void> _selectMeter(MeterEntity meter) async {
    if (_isActivating) return;
    final previous = _meters;
    setState(() {
      _isActivating = true;
      _meters = _meters
          .map(
            (m) => MeterEntity(
              id: m.id,
              meterNumber: m.meterNumber,
              label: m.label,
              isActive: m.id == meter.id,
              meterType: m.meterType,
              createdAt: m.createdAt,
            ),
          )
          .toList(growable: false);
    });
    try {
      if (meter.id != null && Get.isRegistered<AppDatabase>()) {
        final db = Get.find<AppDatabase>();
        await db.activateMeterAtomically(meter.id!);
      }
      await _refreshDependentControllers();
      if (mounted) context.go('/main-home');
    } catch (_) {
      if (mounted) {
        setState(() => _meters = previous);
      }
    } finally {
      if (mounted) setState(() => _isActivating = false);
    }
  }

  Future<void> _openAddMeterSheet() async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final palette = AppColorPalette.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: Material(
          color: palette.surfaceContainerLowest,
          borderRadius: const BorderRadius.vertical(
            top: AppShapeTokens.extraLarge,
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isArabic ? 'إضافة عداد جديد' : 'Add New Meter',
                        style: AppTypography.textTheme.headlineSmall?.copyWith(
                          color: palette.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.medium),
                MeterSetupForm(
                  submitLabel:
                      isArabic ? 'إضافة والدخول' : 'Add Meter & Continue',
                  onMeterCreated: (_) {
                    _refreshDependentControllers();
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (mounted) context.go('/main-home');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      key: const ValueKey('meter-selection-screen'),
      backgroundColor: palette.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.large),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: palette.primaryContainer.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.electric_meter_outlined,
                        size: 30,
                        color: palette.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  Text(
                    isArabic
                        ? 'اختر العداد للمتابعة'
                        : 'Choose a meter to continue',
                    style: AppTypography.textTheme.headlineMedium?.copyWith(
                      color: palette.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.micro),
                  Text(
                    isArabic
                        ? 'حدّد العداد النشط لعرض قراءاته وأجهزته وميزانيته.'
                        : 'Select the active meter to view its readings, appliances, and budget.',
                    style: AppTypography.textTheme.bodyMedium?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.large),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ListView.separated(
                            itemCount: _meters.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.small),
                            itemBuilder: (context, index) {
                              final meter = _meters[index];
                              final isDigital =
                                  meter.meterType.toLowerCase() == 'digital';
                              return AppSurfaceCard(
                                padding: EdgeInsets.zero,
                                borderRadius: const BorderRadius.all(
                                  AppShapeTokens.large,
                                ),
                                borderColor: meter.isActive
                                    ? palette.secondary
                                    : palette.outlineVariant.withValues(
                                        alpha: 0.25,
                                      ),
                                elevation: meter.isActive ? 2 : 0,
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.medium,
                                    vertical: AppSpacing.small,
                                  ),
                                  leading: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: meter.isActive
                                          ? palette.secondaryContainer
                                                .withValues(alpha: 0.5)
                                          : palette.surfaceContainer,
                                      borderRadius: const BorderRadius.all(
                                        AppShapeTokens.medium,
                                      ),
                                    ),
                                    child: Icon(
                                      isDigital
                                          ? Icons.credit_card_outlined
                                          : Icons.speed_outlined,
                                      color: meter.isActive
                                          ? palette.secondary
                                          : palette.primary,
                                    ),
                                  ),
                                  title: Text(
                                    meter.label,
                                    style: AppTypography.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.small,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: palette.surfaceContainerHigh,
                                            borderRadius:
                                                const BorderRadius.all(
                                                  AppShapeTokens.pill,
                                                ),
                                          ),
                                          child: Text(
                                            isDigital
                                                ? (isArabic
                                                      ? 'عداد ديجيتال مسبق الدفع'
                                                      : 'Digital Prepaid Meter')
                                                : (isArabic
                                                      ? 'عداد ميكانيكي'
                                                      : 'Mechanical Meter'),
                                            style: AppTypography
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(
                                                  color: palette.onSurfaceVariant,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  trailing: meter.isActive
                                      ? Icon(
                                          Icons.check_circle,
                                          color: palette.secondary,
                                        )
                                      : Icon(
                                          Icons.chevron_right,
                                          color: palette.onSurfaceVariant,
                                        ),
                                  onTap: () => _selectMeter(meter),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  AppButton(
                    key: const ValueKey('meter-selection-add-new'),
                    onPressed: _openAddMeterSheet,
                    expand: true,
                    leadingIcon: const Icon(Icons.add),
                    child: Text(
                      isArabic ? '+ إضافة عداد جديد' : '+ Add New Meter',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
