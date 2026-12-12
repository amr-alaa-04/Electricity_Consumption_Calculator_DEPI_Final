import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/database/active_meter_controller.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/entities/meter_entity.dart';
import '../../../../core/theme/app_color_palette.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../analytics/presentation/controllers/analytics_controller.dart';
import '../../../appliances/presentation/controllers/appliances_controller.dart';
import '../../../budget/presentation/controllers/budget_management_controller.dart';
import '../controllers/reading_history_controller.dart';
import '../controllers/readings_controller.dart';
import 'meter_setup_form_sheet.dart';

/// Bottom sheet allowing the user to switch active meters, add, or delete meters.
class MeterSwitcherSheet extends StatefulWidget {
  const MeterSwitcherSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const MeterSwitcherSheet(),
    );
  }

  @override
  State<MeterSwitcherSheet> createState() => _MeterSwitcherSheetState();
}

class _MeterSwitcherSheetState extends State<MeterSwitcherSheet> {
  List<MeterEntity> _meters = const [];
  bool _isAdding = false;
  bool _isLoading = true;
  bool _isSwitching = false;

  @override
  void initState() {
    super.initState();
    _loadMeters();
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

  Future<void> _refreshAllMeterControllers() async {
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
    if (_isSwitching || meter.id == null || !Get.isRegistered<AppDatabase>()) {
      return;
    }
    final previous = _meters;
    setState(() {
      _isSwitching = true;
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
      final db = Get.find<AppDatabase>();
      await db.activateMeterAtomically(meter.id!);
      await _refreshAllMeterControllers();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _meters = previous;
          _isSwitching = false;
        });
      }
    }
  }

  Future<void> _deleteMeter(MeterEntity meter) async {
    if (meter.id == null || meter.isActive || !Get.isRegistered<AppDatabase>()) {
      return;
    }
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isArabic ? 'حذف العداد؟' : 'Delete Meter?'),
        content: Text(
          isArabic
              ? 'سيتم حذف "${meter.label}" وجميع قراءاته وأجهزته وميزانيته نهائياً.'
              : 'Delete "${meter.label}" and all of its readings, appliances, and budget?',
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
    if (confirmed != true || !mounted) return;

    final previous = _meters;
    setState(() {
      _meters = _meters.where((m) => m.id != meter.id).toList(growable: false);
    });
    try {
      await Get.find<AppDatabase>().deleteMeterCascade(meter.id!);
    } catch (_) {
      if (mounted) {
        setState(() => _meters = previous);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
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
                      _isAdding
                          ? (isArabic ? 'إضافة عداد جديد' : 'Add New Meter')
                          : (isArabic ? 'إدارة وتبديل العدادات' : 'Manage & Switch Meters'),
                      style: AppTypography.textTheme.headlineSmall?.copyWith(
                        color: palette.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _isAdding
                        ? setState(() => _isAdding = false)
                        : Navigator.of(context).pop(false),
                    icon: Icon(_isAdding ? Icons.arrow_back : Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.medium),
              if (_isAdding)
                MeterSetupForm(
                  submitLabel: isArabic ? 'إضافة وتفعيل العداد' : 'Add & Activate Meter',
                  onMeterCreated: (_) async {
                    await _refreshAllMeterControllers();
                    if (!context.mounted) return;
                    Navigator.of(context).pop(true);
                  },
                )
              else if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.large),
                    child: CircularProgressIndicator(),
                  ),
                )
              else ...[
                if (_meters.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.medium),
                    child: Text(
                      isArabic
                          ? 'لا توجد عدادات مسجلة بعد.'
                          : 'No meters registered yet.',
                      textAlign: TextAlign.center,
                      style: AppTypography.textTheme.bodyMedium?.copyWith(
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  for (final m in _meters) ...[
                    ListTile(
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(AppShapeTokens.medium),
                      ),
                      tileColor: m.isActive
                          ? palette.secondaryContainer.withValues(alpha: 0.4)
                          : palette.surfaceContainerLow,
                      leading: Icon(
                        m.meterType.toLowerCase() == 'digital'
                            ? Icons.credit_card_outlined
                            : Icons.speed_outlined,
                        color: m.isActive ? palette.secondary : palette.primary,
                      ),
                      title: Text(
                        m.label,
                        style: AppTypography.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        m.meterType.toLowerCase() == 'digital'
                            ? (isArabic
                                  ? 'عداد ديجيتال (مسبق الدفع)'
                                  : 'Digital Prepaid')
                            : (isArabic ? 'عداد ميكانيكي' : 'Mechanical'),
                      ),
                      trailing: m.isActive
                          ? Icon(Icons.check_circle, color: palette.secondary)
                          : IconButton(
                              tooltip: isArabic ? 'حذف العداد' : 'Delete Meter',
                              icon: Icon(
                                Icons.delete_outline,
                                color: palette.error,
                              ),
                              onPressed: () => _deleteMeter(m),
                            ),
                      onTap: () => _selectMeter(m),
                    ),
                    const SizedBox(height: AppSpacing.small),
                  ],
                const SizedBox(height: AppSpacing.small),
                AppButton(
                  key: const ValueKey('meter-switcher-add-new'),
                  onPressed: () => setState(() => _isAdding = true),
                  expand: true,
                  leadingIcon: const Icon(Icons.add),
                  child: Text(isArabic ? '+ إضافة عداد جديد' : '+ Add New Meter'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
