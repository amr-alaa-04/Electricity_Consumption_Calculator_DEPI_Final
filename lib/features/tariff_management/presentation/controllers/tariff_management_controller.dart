import 'dart:async';

import 'package:get/get.dart';

import '../../../../core/database/active_meter_controller.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/entities/meter_entity.dart';
import '../../../../core/database/entities/tariff_tier_entity.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../budget/services/egyptian_tariff_solver.dart';
import '../../domain/entities/tariff_management_data.dart';
import '../../domain/entities/tariff_tier.dart';

/// Reactive controller for [TariffManagementScreen] backed by Floor SQLite
/// and scoped strictly to the active [MeterEntity].
class TariffManagementController extends GetxController {
  final isLoading = true.obs;
  final hasError = false.obs;
  final data = Rxn<TariffManagementData>();
  final liveCycleKwh = 0.0.obs;
  final isDigitalPrepaid = false.obs;
  final activeMeterName = ''.obs;

  Worker? _meterWorker;

  @override
  void onInit() {
    super.onInit();
    if (!Get.isRegistered<ActiveMeterController>()) {
      Get.put<ActiveMeterController>(ActiveMeterController(), permanent: true);
    }
    _meterWorker = ever(
      Get.find<ActiveMeterController>().activeMeter,
      (_) => unawaited(loadTariffData()),
    );
    unawaited(loadTariffData());
  }

  @override
  void onClose() {
    _meterWorker?.dispose();
    super.onClose();
  }

  Future<void> loadTariffData() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      if (!Get.isRegistered<AppDatabase>()) {
        data.value = _buildSnapshot(cycleKwh: 0.0);
        return;
      }

      final db = Get.find<AppDatabase>();
      final activeMeter = Get.find<ActiveMeterController>().activeMeter.value ??
          await db.meterDao.getActiveMeter();
      if (isClosed) return;
      final meterId = activeMeter?.id;
      final isDigital =
          (activeMeter?.meterType.toLowerCase() ?? 'mechanical') == 'digital';

      isDigitalPrepaid.value = isDigital;
      activeMeterName.value = activeMeter?.label ?? '';

      var cycleKwh = 0.0;
      if (meterId != null) {
        if (isDigital) {
          final meterAppliances =
              await db.applianceDao.getAppliancesByMeter(meterId);
          for (final a in meterAppliances) {
            cycleKwh +=
                (a.ratedPowerWatts *
                    a.quantity *
                    a.operatingHoursPerDay *
                    a.operatingDaysPerMonth) /
                1000.0;
          }
        } else {
          final budget = await db.budgetDao.getBudgetForMeter(meterId);
          final cycleDay = (budget?.billingCycleStartDay ?? 1).clamp(1, 28);
          final now = DateTime.now();
          final cycleStart = now.day >= cycleDay
              ? DateTime(now.year, now.month, cycleDay)
              : DateTime(now.year, now.month - 1, cycleDay);
          final cycleStartMs = cycleStart.millisecondsSinceEpoch;

          final meterReadings = await db.readingDao.getReadingsByMeter(meterId);
          for (final r in meterReadings) {
            if (!r.isBaseline &&
                r.readingDate >= cycleStartMs &&
                r.consumptionDifference > 0) {
              cycleKwh += r.consumptionDifference;
            }
          }
        }
      }
      if (isClosed) return;

      liveCycleKwh.value = cycleKwh < 0 || !cycleKwh.isFinite ? 0.0 : cycleKwh;

      final versions = await db.tariffDao.getTariffVersions();
      final activeVersion = versions.where((v) => v.isActive).firstOrNull ??
          versions.firstOrNull;
      final dbTiers = activeVersion?.id != null
          ? await db.tariffDao.getTiersForVersion(activeVersion!.id!)
          : const <TariffTierEntity>[];
      if (isClosed) return;

      final EgyptianTariffSolver solver;
      if (dbTiers.isNotEmpty) {
        final sortedDbTiers = [...dbTiers]
          ..sort((a, b) => a.tierNumber.compareTo(b.tierNumber));
        var prevEnd = 0.0;
        final customBrackets = <TariffBracket>[];
        for (var i = 0; i < sortedDbTiers.length; i++) {
          final t = sortedDbTiers[i];
          final fromKwh = i == 0 ? 0.0 : prevEnd;
          final toKwh = t.rangeEndKwh == null
              ? double.infinity
              : t.rangeEndKwh!.toDouble();
          customBrackets.add(
            TariffBracket(
              fromKwh: fromKwh,
              toKwh: toKwh,
              ratePerKwh: t.rateEgpPerKwh.isFinite && t.rateEgpPerKwh >= 0
                  ? t.rateEgpPerKwh
                  : 0.0,
              customerServiceCharge:
                  t.customerServiceCharge.isFinite && t.customerServiceCharge >= 0
                  ? t.customerServiceCharge
                  : 0.0,
            ),
          );
          if (toKwh.isFinite) prevEnd = toKwh;
        }
        solver = EgyptianTariffSolver(tiers: customBrackets);
      } else {
        solver = EgyptianTariffSolver.defaultEgyptianResidential;
      }

      final snapshot = _buildSnapshot(
        cycleKwh: liveCycleKwh.value,
        solver: solver,
      );
      data.value = snapshot;
      if (meterId != null && liveCycleKwh.value > 0) {
        final appSettings = await db.settingsDao.getSettings();
        if (appSettings?.tariffAlertsEnabled ?? true) {
          unawaited(
            NotificationService.triggerTariffTierAlert(
              meterId: meterId,
              tierNumber: snapshot.activeTierNumber,
              cycleKwh: liveCycleKwh.value,
            ),
          );
        }
      }
    } catch (_) {
      if (!isClosed) {
        hasError.value = true;
      }
    } finally {
      if (!isClosed) {
        isLoading.value = false;
      }
    }
  }

  TariffManagementData _buildSnapshot({
    required double cycleKwh,
    EgyptianTariffSolver? solver,
  }) {
    final activeSolver =
        solver ?? EgyptianTariffSolver.defaultEgyptianResidential;
    final activeTierNumber = activeSolver.tierIndexForKwh(cycleKwh) + 1;
    final brackets = activeSolver.tiers.length >= 7
        ? activeSolver.tiers
        : EgyptianTariffSolver.defaultTiers;

    // Proportional widths across the 0..650 kWh visual progress track:
    // 50, 50, 100, 150, 300 -> 8%, 8%, 15%, 23%, 46%
    const shares = <int?>[8, 8, 15, 23, 46, null, null];
    final tiers = <TariffTier>[
      for (var i = 0; i < brackets.length; i++)
        TariffTier(
          id: '${i + 1}',
          tierNumbers: [i + 1],
          rangeStartKwh: i == 0 ? 0 : brackets[i].fromKwh.round() + 1,
          rangeEndKwh: brackets[i].toKwh.isFinite
              ? brackets[i].toKwh.round()
              : null,
          rateEgpPerKwh: brackets[i].ratePerKwh,
          isActive: activeTierNumber == i + 1,
          progressSharePercent: i < shares.length ? shares[i] : null,
          isAboveRange: !brackets[i].toKwh.isFinite,
        ),
    ];

    return TariffManagementData(
      effectiveDate: DateTime(2024, 8, 1),
      currentConsumptionKwh: cycleKwh.round(),
      activeTierNumber: activeTierNumber,
      totalTierCount: tiers.length,
      tiers: tiers,
      previousVersions: const [],
    );
  }
}
