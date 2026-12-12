import '../domain/entities/bill_tariff_tier.dart';
import '../domain/entities/bill_breakdown_summary.dart';
import '../domain/entities/bill_saving_insight_data.dart';
import '../domain/entities/bill_fees_breakdown_data.dart';

/// Static illustrative values from the Screen 19 design reference.
///
/// They are presentation samples, not values from a live bill calculation.
abstract final class BillBreakdownDemoData {
  static const fees = BillFeesBreakdownData(
    customerServiceTierNumber: 4,
    customerServiceFeeEgp: 11,
    municipalFeesEgp: 6,
    consumptionSubtotalEgp: 323.50,
    previousAccumulatedFeesEgp: 145,
    estimatedBillTotalEgp: 485.50,
  );

  static final summary = BillBreakdownSummary(
    activeTierNumber: 4,
    billingPeriodStart: DateTime(2023, 9, 15),
    billingPeriodEnd: DateTime(2023, 10, 15),
    billingPeriodDays: 30,
    estimatedTotalEgp: 485.50,
    usageKwh: 342,
  );

  static const savings = BillSavingInsightData(
    currentTierNumber: 4,
    targetTierNumber: 3,
    suggestedReductionKwh: 42,
    estimatedSavingsEgp: 112,
  );

  static const List<BillTariffTier> tariffTiers = [
    BillTariffTier(
      tierNumber: 1,
      rangeStartKwh: 0,
      rangeEndKwh: 50,
      allocatedKwh: 50,
      capacityKwh: 50,
      rateEgpPerKwh: 0.58,
      costEgp: 29,
      progress: 1,
      status: BillTariffTierStatus.completed,
    ),
    BillTariffTier(
      tierNumber: 2,
      rangeStartKwh: 51,
      rangeEndKwh: 100,
      allocatedKwh: 50,
      capacityKwh: 50,
      rateEgpPerKwh: 0.68,
      costEgp: 34,
      progress: 1,
      status: BillTariffTierStatus.completed,
    ),
    BillTariffTier(
      tierNumber: 3,
      rangeStartKwh: 101,
      rangeEndKwh: 200,
      allocatedKwh: 100,
      capacityKwh: 100,
      rateEgpPerKwh: 0.83,
      costEgp: 83,
      progress: 1,
      status: BillTariffTierStatus.completed,
    ),
    BillTariffTier(
      tierNumber: 4,
      rangeStartKwh: 201,
      rangeEndKwh: 350,
      allocatedKwh: 142,
      capacityKwh: 150,
      rateEgpPerKwh: 1.25,
      costEgp: 177.5,
      progress: 0.946,
      status: BillTariffTierStatus.active,
      remainingKwh: 8,
    ),
    BillTariffTier(
      tierNumber: 5,
      rangeStartKwh: 351,
      rangeEndKwh: 650,
      allocatedKwh: 0,
      capacityKwh: 300,
      rateEgpPerKwh: 1.40,
      costEgp: 0,
      progress: 0,
      status: BillTariffTierStatus.upcoming,
    ),
  ];
}
