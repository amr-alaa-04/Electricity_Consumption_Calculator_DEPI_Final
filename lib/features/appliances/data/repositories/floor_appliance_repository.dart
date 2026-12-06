import 'package:dartx/dartx.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/entities/appliance_entity.dart';
import '../../../budget/services/egyptian_tariff_solver.dart';
import '../../domain/entities/appliance.dart';
import '../../domain/entities/appliance_category.dart';
import '../../domain/entities/appliance_dashboard_data.dart';
import '../../domain/entities/appliance_form_draft.dart';
import '../../domain/entities/appliance_management_summary.dart';
import '../../domain/repositories/appliance_repository.dart';

/// Floor SQLite-backed implementation of [ApplianceRepository].
class FloorApplianceRepository implements ApplianceRepository {
  FloorApplianceRepository(this._db);

  final AppDatabase _db;

  @override
  Future<ApplianceDashboardData> getDashboardData() async {
    final activeMeter = await _db.meterDao.getActiveMeter();
    final entities =
        await _db.applianceDao.getAppliancesByMeter(activeMeter?.id ?? 1);
    return _buildDashboard(entities);
  }

  Stream<ApplianceDashboardData> watchDashboardData() async* {
    final activeMeter = await _db.meterDao.getActiveMeter();
    yield* _db.applianceDao
        .watchAppliancesByMeter(activeMeter?.id ?? 1)
        .map(_buildDashboard);
  }

  Future<void> saveDraft(ApplianceFormDraft draft) async {
    final existingId = draft.id != null ? int.tryParse(draft.id!) : null;
    final activeMeter = await _db.meterDao.getActiveMeter();
    final meterId = activeMeter?.id ?? 1;
    final all = await _db.applianceDao.getAppliancesByMeter(meterId);
    await _db.applianceDao.upsertAppliance(
      ApplianceEntity(
        id: existingId,
        meterId: meterId,
        name: draft.name,
        category: draft.category.name,
        ratedPowerWatts: draft.powerWatts,
        voltage: draft.voltage,
        isLed: draft.isLed,
        operatingHoursPerDay: draft.operatingHoursPerDay,
        operatingDaysPerMonth: draft.operatingDaysPerMonth,
        quantity: draft.quantity,
        userRank: all.length + 1,
      ),
    );
  }

  Future<void> deleteById(String id) async {
    final parsed = int.tryParse(id);
    if (parsed == null) return;
    await _db.applianceDao.deleteApplianceById(parsed);
  }

  ApplianceDashboardData _buildDashboard(List<ApplianceEntity> entities) {
    final appliances = entities.map((e) {
      final category = ApplianceCategory.values.firstWhere(
        (c) => c.name == e.category,
        orElse: () => ApplianceCategory.other,
      );
      final kwh =
          (e.ratedPowerWatts * e.quantity / 1000.0) *
          e.operatingHoursPerDay *
          e.operatingDaysPerMonth;
      final estCost = EgyptianTariffSolver.defaultEgyptianResidential.consumptionCostForKwh(kwh);
      return Appliance(
        id: '${e.id ?? 0}',
        name: e.name,
        category: category,
        ratedPowerWatts: e.ratedPowerWatts,
        ratedVoltageVolts: e.voltage,
        operatingHoursPerDay: e.operatingHoursPerDay,
        operatingDaysPerMonth: e.operatingDaysPerMonth,
        monthlyConsumptionKwh: kwh,
        monthlyEstimatedCostEgp: estCost,
        quantity: e.quantity,
        isLed: e.isLed,
        standbyPowerWatts: e.standbyPowerWatts,
        notes: e.notes,
      );
    }).toList(growable: false);

    final totalKwh = appliances.sumBy((a) => a.monthlyConsumptionKwh);
    final totalCost =
        EgyptianTariffSolver.defaultEgyptianResidential.kwhToCost(totalKwh);
    final largest = appliances.maxBy((a) => a.monthlyConsumptionKwh);
    final share = (totalKwh > 0 && largest != null)
        ? ((largest.monthlyConsumptionKwh / totalKwh) * 100).round()
        : 0;
    final tier =
        EgyptianTariffSolver.defaultEgyptianResidential.tierIndexForKwh(totalKwh) + 1;

    return ApplianceDashboardData(
      summary: ApplianceManagementSummary(
        activeApplianceCount: appliances.length,
        efficiencyPercent: appliances.isEmpty ? 100 : 85,
        totalMonthlyConsumptionKwh: totalKwh,
        estimatedMonthlyCostEgp: totalCost,
        tariffTierNumber: tier,
        largestConsumerApplianceId: largest?.id ?? '',
        largestConsumerSharePercent: share,
      ),
      appliances: appliances,
    );
  }
}
