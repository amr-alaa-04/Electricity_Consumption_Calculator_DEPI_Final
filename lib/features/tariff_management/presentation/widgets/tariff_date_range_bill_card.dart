import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/database/active_meter_controller.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/entities/reading_record_entity.dart';
import '../../../../core/theme/app_color_palette.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../budget/services/egyptian_tariff_solver.dart';

enum _RangePreset { currentCycle, last30Days, custom }

/// Localized "From Date -> To Date" bill calculator backed by [ReadingDao].
class TariffDateRangeBillCard extends StatefulWidget {
  const TariffDateRangeBillCard({super.key});

  @override
  State<TariffDateRangeBillCard> createState() =>
      _TariffDateRangeBillCardState();
}

class _TariffDateRangeBillCardState extends State<TariffDateRangeBillCard> {
  _RangePreset _preset = _RangePreset.currentCycle;
  late DateTime _fromDate;
  late DateTime _toDate;
  List<ReadingRecordEntity> _rangeReadings = const [];
  bool _isLoading = false;
  Worker? _meterWorker;

  @override
  void initState() {
    super.initState();
    _applyPreset(_RangePreset.currentCycle, fetch: false);
    if (Get.isRegistered<ActiveMeterController>()) {
      _meterWorker = ever(
        Get.find<ActiveMeterController>().activeMeter,
        (_) => unawaited(_loadReadings()),
      );
    }
    unawaited(_loadReadings());
  }

  int _loadGeneration = 0;

  @override
  void dispose() {
    _meterWorker?.dispose();
    super.dispose();
  }

  void _applyPreset(_RangePreset preset, {bool fetch = true}) {
    final now = DateTime.now();
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    if (preset == _RangePreset.currentCycle) {
      _fromDate = DateTime(now.year, now.month, 1);
      _toDate = todayEnd;
    } else if (preset == _RangePreset.last30Days) {
      final start = now.subtract(const Duration(days: 29));
      _fromDate = DateTime(start.year, start.month, start.day);
      _toDate = todayEnd;
    }
    _preset = preset;
    if (fetch) {
      unawaited(_loadReadings());
    }
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year - 1, now.month, now.day);
    final lastDate = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    final clampedStart = _fromDate.isBefore(firstDate) ? firstDate : _fromDate;
    final clampedEnd = _toDate.isAfter(lastDate)
        ? lastDate
        : (_toDate.isBefore(clampedStart) ? clampedStart : _toDate);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: DateTimeRange(start: clampedStart, end: clampedEnd),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _preset = _RangePreset.custom;
      _fromDate = DateTime(
        picked.start.year,
        picked.start.month,
        picked.start.day,
      );
      _toDate = DateTime(
        picked.end.year,
        picked.end.month,
        picked.end.day,
        23,
        59,
        59,
        999,
      );
    });
    await _loadReadings();
  }

  Future<void> _loadReadings() async {
    if (!Get.isRegistered<AppDatabase>()) return;
    final generation = ++_loadGeneration;
    if (mounted) setState(() => _isLoading = true);
    try {
      final db = Get.find<AppDatabase>();
      final activeMeter = Get.isRegistered<ActiveMeterController>()
          ? (Get.find<ActiveMeterController>().activeMeter.value ??
              await db.meterDao.getActiveMeter())
          : await db.meterDao.getActiveMeter();
      final meterId = activeMeter?.id;
      if (meterId == null) {
        if (mounted && generation == _loadGeneration) {
          setState(() => _rangeReadings = const []);
        }
        return;
      }
      if (_preset == _RangePreset.currentCycle) {
        final config = await db.budgetDao.getBudgetForMeter(meterId);
        final cycleDay = (config?.billingCycleStartDay ?? 1).clamp(1, 28);
        final now = DateTime.now();
        _fromDate = now.day >= cycleDay
            ? DateTime(now.year, now.month, cycleDay)
            : DateTime(now.year, now.month - 1, cycleDay);
      }
      final all = await db.readingDao.getReadingsByMeter(meterId);
      final fromMs = _fromDate.millisecondsSinceEpoch;
      final toMs = _toDate.millisecondsSinceEpoch;
      final filtered =
          all
              .where((r) => r.readingDate >= fromMs && r.readingDate <= toMs)
              .toList()
            ..sort((a, b) => a.readingDate.compareTo(b.readingDate));
      if (!mounted || generation != _loadGeneration) return;
      setState(() => _rangeReadings = filtered);
    } catch (_) {
      if (mounted && generation == _loadGeneration) {
        setState(() => _rangeReadings = const []);
      }
    } finally {
      if (mounted && generation == _loadGeneration) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final matLoc = MaterialLocalizations.of(context);

    final startMeter =
        _rangeReadings.isNotEmpty ? _rangeReadings.first.currentReading : 0.0;
    final endMeter =
        _rangeReadings.isNotEmpty ? _rangeReadings.last.currentReading : 0.0;
    final totalKwh = _rangeReadings.length >= 2
        ? max(0.0, endMeter - startMeter)
        : _rangeReadings.fold<double>(
            0.0,
            (sum, r) => sum + max(0.0, r.consumptionDifference),
          );
    const solver = EgyptianTariffSolver.defaultEgyptianResidential;
    final totalCost = solver.kwhToCost(totalKwh);
    final daysCount = max(1, _toDate.difference(_fromDate).inDays + 1);
    final avgDailyKwh = totalKwh / daysCount;
    final tier = solver.tierIndexForKwh(totalKwh) + 1;

    return AppSurfaceCard(
      key: const ValueKey('tariff-date-range-card'),
      padding: const EdgeInsets.all(AppSpacing.medium),
      borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
      elevation: 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.date_range_outlined, color: palette.primary, size: 20),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: Text(
                  isArabic
                      ? 'حاسبة الفاتورة لفترة مخصصة'
                      : 'Billing Period Date-Range Calculator',
                  style: AppTypography.textTheme.titleMedium?.copyWith(
                    color: palette.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.small),
          Wrap(
            spacing: AppSpacing.small,
            runSpacing: AppSpacing.micro,
            children: [
              ChoiceChip(
                label: Text(isArabic ? 'الدورة الحالية' : 'Current Cycle'),
                selected: _preset == _RangePreset.currentCycle,
                onSelected: (_) => setState(
                  () => _applyPreset(_RangePreset.currentCycle),
                ),
              ),
              ChoiceChip(
                label: Text(isArabic ? 'آخر 30 يوم' : 'Last 30 Days'),
                selected: _preset == _RangePreset.last30Days,
                onSelected: (_) => setState(
                  () => _applyPreset(_RangePreset.last30Days),
                ),
              ),
              ChoiceChip(
                label: Text(isArabic ? 'فترة مخصصة' : 'Custom Range'),
                selected: _preset == _RangePreset.custom,
                onSelected: (_) => unawaited(_pickCustomRange()),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            '${matLoc.formatMediumDate(_fromDate)}  →  ${matLoc.formatMediumDate(_toDate)}',
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.medium),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_rangeReadings.length < 2)
            Container(
              padding: const EdgeInsets.all(AppSpacing.medium),
              decoration: BoxDecoration(
                color: palette.surfaceContainerLow,
                borderRadius: const BorderRadius.all(AppShapeTokens.medium),
              ),
              child: Text(
                isArabic
                    ? 'سجّل قراءتين على الأقل في هذه الفترة لحساب الاستهلاك والفاتورة'
                    : 'Log at least 2 readings in this range to calculate usage & bill',
                textAlign: TextAlign.center,
                style: AppTypography.textTheme.bodySmall?.copyWith(
                  color: palette.onSurfaceVariant,
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(AppSpacing.small),
              decoration: BoxDecoration(
                color: palette.surfaceContainerLow,
                borderRadius: const BorderRadius.all(AppShapeTokens.medium),
              ),
              child: Column(
                children: [
                  _MetricRow(
                    label: isArabic ? 'قراءة العداد (من ← إلى)' : 'Meter (Start → End)',
                    value:
                        '${startMeter.toStringAsFixed(0)} → ${endMeter.toStringAsFixed(0)} kWh',
                  ),
                  _MetricRow(
                    label: isArabic ? 'إجمالي الاستهلاك' : 'Total Consumption',
                    value: '${totalKwh.toStringAsFixed(1)} kWh',
                  ),
                  _MetricRow(
                    label: isArabic ? 'التكلفة التقديرية' : 'Estimated Bill',
                    value: '${totalCost.toStringAsFixed(2)} ${isArabic ? 'ج.م' : 'EGP'}',
                  ),
                  _MetricRow(
                    label: isArabic ? 'المتوسط اليومي ($daysCount يوم)' : 'Daily Avg ($daysCount days)',
                    value: '${avgDailyKwh.toStringAsFixed(1)} kWh/day',
                  ),
                  _MetricRow(
                    label: isArabic ? 'الشريحة' : 'Tariff Slab',
                    value: isArabic ? 'الشريحة $tier' : 'Tier $tier',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.textTheme.bodySmall?.copyWith(
                color: palette.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: AppTypography.textTheme.bodySmall?.copyWith(
              color: palette.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
