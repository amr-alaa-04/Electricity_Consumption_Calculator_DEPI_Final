import 'dart:async';

import 'package:get/get.dart';

import '../../../../core/database/active_meter_controller.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/entities/meter_entity.dart';
import '../../../../core/database/entities/tariff_tier_entity.dart';
import '../../../budget/services/egyptian_tariff_solver.dart';
import '../../domain/entities/tariff_management_data.dart';
import '../../domain/entities/tariff_tier.dart';

/// Reactive controller for [TariffManagementScreen] backed by Floor SQLite
/// and scoped strictly to the active [MeterEntity].
class TariffManagementController extends GetxController {
  final isLoading = true.obs;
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
    try {
      if (!Get.isRegistered<AppDatabase>()) {
        data.value = _buildSnapshot(cycleKwh: 0.0);
        return;
      }

      final db = Get.find<AppDatabase>();
      final activeMeter = Get.find<ActiveMeterController>().activeMeter.value ??
          await db.meterDao.getActiveMeter();
      final meterId = activeMeter?.id;
      final isDigital =
          (activeMeter?.meterType.toLowerCase() ?? 'mechanical') == 'digital';

      isDigitalPrepaid.value = isDigital;
      activeMeterName.value = activeMeter?.label ?? '';

      var cycleKwh = 0.0;
      if (meterId != null) {
        if (isDigital) {
          final allAppliances = await db.applianceDao.getAllAppliances();
          for (final a in allAppliances) {
            if (a.meterId == meterId) {
              cycleKwh +=
                  (a.ratedPowerWatts *
                      a.quantity *
                      a.operatingHoursPerDay *
                      a.operatingDaysPerMonth) /
                  1000.0;
            }
          }
        } else {
          final budget = await db.budgetDao.getBudgetForMeter(meterId);
          final cycleDay = (budget?.billingCycleStartDay ?? 1).clamp(1, 28);
          final now = DateTime.now();
          final cycleStart = now.day >= cycleDay
              ? DateTime(now.year, now.month, cycleDay)
              : DateTime(now.year, now.month - 1, cycleDay);
          final cycleStartMs = cycleStart.millisecondsSinceEpoch;

          final allReadings = await db.readingDao.getAllReadings();
          for (final r in allReadings) {
            if (r.meterId == meterId && r.readingDate >= cycleStartMs) {
              cycleKwh += r.consumptionDifference;
            }
          }
        }
      }

      liveCycleKwh.value = cycleKwh < 0 ? 0.0 : cycleKwh;

      final versions = await db.tariffDao.getTariffVersions();
      final activeVersion = versions.where((v) => v.isActive).firstOrNull ??
          versions.firstOrNull;
      final dbTiers = activeVersion?.id != null
          ? await db.tariffDao.getTiersForVersion(activeVersion!.id!)
          : const <TariffTierEntity>[];

      final tierRates = dbTiers.isNotEmpty
          ? dbTiers.map((t) => t.rateEgpPerKwh).toList(growable: false)
          : EgyptianTariffSolver.defaultTiers
              .map((t) => t.ratePerKwh)
              .toList(growable: false);

      data.value = _buildSnapshot(
        cycleKwh: liveCycleKwh.value,
        rates: tierRates,
      );
    } finally {
      isLoading.value = false;
    }
  }

  TariffManagementData _buildSnapshot({
    required double cycleKwh,
    List<double>? rates,
  }) {
    final activeTierNumber =
        EgyptianTariffSolver.defaultEgyptianResidential.tierIndexForKwh(
          cycleKwh,
        ) +
        1;
    final effectiveRates = (rates != null && rates.length >= 7)
        ? rates
        : EgyptianTariffSolver.defaultTiers
            .map((t) => t.ratePerKwh)
            .toList(growable: false);

    // Proportional widths across the 0..650 kWh visual progress track:
    // 50, 50, 100, 150, 300 -> 8%, 8%, 15%, 23%, 46%
    final tiers = <TariffTier>[
      TariffTier(
        id: '1',
        tierNumbers: const [1],
        rangeStartKwh: 0,
        rangeEndKwh: 50,
        rateEgpPerKwh: effectiveRates[0],
        isActive: activeTierNumber == 1,
        progressSharePercent: 8,
      ),
      TariffTier(
        id: '2',
        tierNumbers: const [2],
        rangeStartKwh: 51,
        rangeEndKwh: 100,
        rateEgpPerKwh: effectiveRates[1],
        isActive: activeTierNumber == 2,
        progressSharePercent: 8,
      ),
      TariffTier(
        id: '3',
        tierNumbers: const [3],
        rangeStartKwh: 101,
        rangeEndKwh: 200,
        rateEgpPerKwh: effectiveRates[2],
        isActive: activeTierNumber == 3,
        progressSharePercent: 15,
      ),
      TariffTier(
        id: '4',
        tierNumbers: const [4],
        rangeStartKwh: 201,
        rangeEndKwh: 350,
        rateEgpPerKwh: effectiveRates[3],
        isActive: activeTierNumber == 4,
        progressSharePercent: 23,
      ),
      TariffTier(
        id: '5',
        tierNumbers: const [5],
        rangeStartKwh: 351,
        rangeEndKwh: 650,
        rateEgpPerKwh: effectiveRates[4],
        isActive: activeTierNumber == 5,
        progressSharePercent: 46,
      ),
      TariffTier(
        id: '6',
        tierNumbers: const [6],
        rangeStartKwh: 651,
        rangeEndKwh: 1000,
        rateEgpPerKwh: effectiveRates[5],
        isActive: activeTierNumber == 6,
      ),
      TariffTier(
        id: '7',
        tierNumbers: const [7],
        rangeStartKwh: 1001,
        rangeEndKwh: null,
        rateEgpPerKwh: effectiveRates[6],
        isActive: activeTierNumber == 7,
        isAboveRange: true,
      ),
    ];

    return TariffManagementData(
      effectiveDate: DateTime(2024, 8, 1),
      currentConsumptionKwh: cycleKwh.round(),
      activeTierNumber: activeTierNumber,
      totalTierCount: 7,
      tiers: tiers,
      previousVersions: const [],
    );
  }
}
