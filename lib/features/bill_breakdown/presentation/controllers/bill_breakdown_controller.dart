import 'dart:async';
import 'dart:math';

import 'package:dartx/dartx.dart';
import 'package:get/get.dart';

import '../../../../core/database/active_meter_controller.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/entities/reading_record_entity.dart';
import '../../../budget/services/egyptian_tariff_solver.dart';
import '../../../readings/data/repositories/floor_reading_history_repository.dart';
import '../../../readings/domain/entities/reading_record.dart';
import '../../domain/entities/bill_breakdown_summary.dart';
import '../../domain/entities/bill_fees_breakdown_data.dart';
import '../../domain/entities/bill_saving_insight_data.dart';
import '../../domain/entities/bill_tariff_tier.dart';

class BillBreakdownBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BillBreakdownController>(() => BillBreakdownController());
  }
}

/// Computes live Egyptian tariff slab breakdown and bill fees from Floor SQLite.
class BillBreakdownController extends GetxController {
  final isLoading = true.obs;
  final hasError = false.obs;
  final summary = Rxn<BillBreakdownSummary>();
  final savingInsight = Rxn<BillSavingInsightData>();
  final tariffTiers = <BillTariffTier>[].obs;
  final fees = Rxn<BillFeesBreakdownData>();

  ReadingRecordEntity? _latestReading;
  double _totalCycleKwh = 0.0;
  Worker? _meterWorker;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<ActiveMeterController>()) {
      _meterWorker = ever(
        Get.find<ActiveMeterController>().activeMeter,
        (_) => unawaited(loadLiveBill()),
      );
    }
    unawaited(loadLiveBill());
  }

  @override
  void onClose() {
    _meterWorker?.dispose();
    super.onClose();
  }

  Future<void> loadLiveBill({double? overrideKwh}) async {
    isLoading.value = true;
    hasError.value = false;
    try {
      final now = DateTime.now();
      var cycleStart = DateTime(now.year, now.month, 1);
      var cycleEnd = DateTime(now.year, now.month + 1, 0);
      var totalKwh = overrideKwh ?? 0.0;

      if (overrideKwh == null && Get.isRegistered<AppDatabase>()) {
        final db = Get.find<AppDatabase>();
        final meter = Get.isRegistered<ActiveMeterController>()
            ? (Get.find<ActiveMeterController>().activeMeter.value ??
                  await db.meterDao.getActiveMeter())
            : await db.meterDao.getActiveMeter();
        final meterId = meter?.id;
        if (meterId != null) {
          final config = await db.budgetDao.getBudgetForMeter(meterId);
          final cycleDay = (config?.billingCycleStartDay ?? 1).clamp(1, 28);
          cycleStart = now.day >= cycleDay
              ? DateTime(now.year, now.month, cycleDay)
              : DateTime(now.year, now.month - 1, cycleDay);
          cycleEnd = DateTime(cycleStart.year, cycleStart.month + 1, cycleDay - 1);

          final isDigital = meter!.meterType.toLowerCase() == 'digital';
          if (isDigital) {
            final appliances = await db.applianceDao.getAppliancesByMeter(meterId);
            _latestReading = null;
            totalKwh = appliances.sumBy(
              (a) =>
                  (a.ratedPowerWatts *
                      a.quantity *
                      a.operatingHoursPerDay *
                      a.operatingDaysPerMonth) /
                  1000.0,
            );
          } else {
            final readings = await db.readingDao.getReadingsByMeter(meterId);
            _latestReading = readings.firstOrNull;
            final cycleStartMs = cycleStart.millisecondsSinceEpoch;
            totalKwh = readings
                .where((r) => r.readingDate >= cycleStartMs)
                .sumBy((r) => max(0.0, r.consumptionDifference));
          }
        }
      }

      _totalCycleKwh = totalKwh;
      _computeBreakdown(
        totalKwh: totalKwh,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
      );
    } catch (_) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  void _computeBreakdown({
    required double totalKwh,
    required DateTime cycleStart,
    required DateTime cycleEnd,
  }) {
    const solver = EgyptianTariffSolver.defaultEgyptianResidential;
    final safeKwh = totalKwh.clamp(0.0, double.infinity);
    final activeIndex = safeKwh <= 0 ? 0 : solver.tierIndexForKwh(safeKwh);
    final activeTierNumber = activeIndex + 1;
    final serviceFee =
        safeKwh <= 0 ? 0.0 : solver.fixedServiceFeeForKwh(safeKwh);
    final subtotal = safeKwh <= 0 ? 0.0 : solver.consumptionCostForKwh(safeKwh);
    final totalCost = safeKwh <= 0 ? 0.0 : solver.kwhToCost(safeKwh);
    final days = max(1, cycleEnd.difference(cycleStart).inDays + 1);

    summary.value = BillBreakdownSummary(
      activeTierNumber: activeTierNumber,
      billingPeriodStart: cycleStart,
      billingPeriodEnd: cycleEnd,
      billingPeriodDays: days,
      estimatedTotalEgp: totalCost,
      usageKwh: safeKwh.round(),
    );

    fees.value = BillFeesBreakdownData(
      customerServiceTierNumber: activeTierNumber,
      customerServiceFeeEgp: serviceFee,
      municipalFeesEgp: 0.0,
      consumptionSubtotalEgp: subtotal,
      previousAccumulatedFeesEgp: 0.0,
      estimatedBillTotalEgp: totalCost,
    );

    if (safeKwh <= 0 || activeIndex == 0) {
      savingInsight.value = const BillSavingInsightData(
        currentTierNumber: 1,
        targetTierNumber: 1,
        suggestedReductionKwh: 0,
        estimatedSavingsEgp: 0,
      );
    } else {
      final prevTierUpper = EgyptianTariffSolver.defaultTiers[activeIndex - 1].toKwh;
      final reduction = max(1, (safeKwh - prevTierUpper).ceil());
      final savings = max(
        0,
        (totalCost - solver.kwhToCost(prevTierUpper)).round(),
      );
      savingInsight.value = BillSavingInsightData(
        currentTierNumber: activeTierNumber,
        targetTierNumber: activeTierNumber - 1,
        suggestedReductionKwh: reduction,
        estimatedSavingsEgp: savings,
      );
    }

    // Build slab-by-slab breakdown matching EgyptianTariffSolver.defaultTiers.
    // Egyptian residential cliff jumps:
    // - >100..650 kWh: Tier 3 absorbs 0..200 kWh (Tiers 1-2 superseded).
    // - >650..1000 kWh: Tier 6 absorbs 0..kwh flat (Tiers 1-5 superseded).
    // - >1000 kWh: Tier 7 absorbs 0..kwh flat (Tiers 1-6 superseded).
    final tiers = <BillTariffTier>[];
    final isTier3Jump = safeKwh > 100.0 && safeKwh <= 650.0;
    final isTier6Flat = safeKwh > 650.0 && safeKwh <= 1000.0;
    final isTier7Flat = safeKwh > 1000.0;
    for (var i = 0; i < EgyptianTariffSolver.defaultTiers.length; i++) {
      final bracket = EgyptianTariffSolver.defaultTiers[i];
      final tierNum = i + 1;
      final endKwh = bracket.toKwh.isInfinite
          ? max(1000.0, safeKwh)
          : bracket.toKwh;
      final capacity = max(1.0, endKwh - bracket.fromKwh);

      double allocated = 0.0;
      double tierCapacity = capacity;
      BillTariffTierStatus status = BillTariffTierStatus.upcoming;

      if (safeKwh > 0) {
        if (isTier7Flat) {
          if (i < 6) {
            allocated = 0.0;
            status = BillTariffTierStatus.completed;
          } else {
            allocated = safeKwh;
            tierCapacity = max(1.0, safeKwh);
            status = BillTariffTierStatus.active;
          }
        } else if (isTier6Flat) {
          if (i < 5) {
            allocated = 0.0;
            status = BillTariffTierStatus.completed;
          } else if (i == 5) {
            allocated = safeKwh;
            tierCapacity = 1000.0;
            status = BillTariffTierStatus.active;
          }
        } else if (isTier3Jump && i < 2) {
          allocated = 0.0;
          status = BillTariffTierStatus.completed;
        } else if (isTier3Jump && i == 2) {
          allocated = min(safeKwh, 200.0);
          tierCapacity = 200.0;
          status = safeKwh > 200.0
              ? BillTariffTierStatus.completed
              : BillTariffTierStatus.active;
        } else if (safeKwh > endKwh && !bracket.toKwh.isInfinite) {
          allocated = capacity;
          status = BillTariffTierStatus.completed;
        } else if (safeKwh > bracket.fromKwh) {
          allocated = safeKwh - bracket.fromKwh;
          status = BillTariffTierStatus.active;
        }
      }

      final progress = (allocated / tierCapacity).clamp(0.0, 1.0);
      final remaining = status == BillTariffTierStatus.active && !bracket.toKwh.isInfinite
          ? max(0.0, tierCapacity - allocated)
          : null;

      tiers.add(
        BillTariffTier(
          tierNumber: tierNum,
          rangeStartKwh: bracket.fromKwh,
          rangeEndKwh: endKwh,
          allocatedKwh: allocated,
          capacityKwh: tierCapacity,
          rateEgpPerKwh: bracket.ratePerKwh,
          costEgp: allocated * bracket.ratePerKwh,
          progress: progress,
          status: status,
          remainingKwh: remaining,
        ),
      );
    }
    tariffTiers.assignAll(tiers);
  }

  /// Saves the latest bill snapshot if not already recorded, or confirms existing history.
  Future<bool> saveToHistory() async {
    if (!Get.isRegistered<AppDatabase>()) return false;
    if (_latestReading != null || _totalCycleKwh <= 0) {
      // Latest reading is already persisted in Floor reading_records.
      return false;
    }
    final db = Get.find<AppDatabase>();
    final repo = FloorReadingHistoryRepository(db);
    await repo.saveNewReading(
      currentReading: _totalCycleKwh,
      previousReading: 0.0,
      recordedAt: DateTime.now(),
      previousReadingDate: DateTime.now().subtract(const Duration(days: 30)),
      inputMethod: ReadingInputMethod.manual,
      estimatedBillCostEgp: summary.value?.estimatedTotalEgp ?? 0.0,
      tariffTier: summary.value?.activeTierNumber ?? 1,
    );
    await loadLiveBill();
    return true;
  }

  String buildShareText(bool isArabic) {
    final s = summary.value;
    final f = fees.value;
    if (s == null || f == null) return '';
    if (isArabic) {
      return 'جول — تفاصيل فاتورة الكهرباء التقديرية\n'
          'الاستهلاك: ${s.usageKwh} ك.و.س (الشريحة ${s.activeTierNumber})\n'
          'قيمة الاستهلاك: ${f.consumptionSubtotalEgp.toStringAsFixed(2)} ج.م\n'
          'مقابل خدمة العملاء: ${f.customerServiceFeeEgp.toStringAsFixed(2)} ج.م\n'
          'الإجمالي التقديري: ${f.estimatedBillTotalEgp.toStringAsFixed(2)} ج.م';
    }
    return 'Joule — Estimated Electricity Bill Breakdown\n'
        'Usage: ${s.usageKwh} kWh (Tier ${s.activeTierNumber})\n'
        'Consumption Subtotal: ${f.consumptionSubtotalEgp.toStringAsFixed(2)} EGP\n'
        'Customer Service Fee: ${f.customerServiceFeeEgp.toStringAsFixed(2)} EGP\n'
        'Estimated Total: ${f.estimatedBillTotalEgp.toStringAsFixed(2)} EGP';
  }
}
