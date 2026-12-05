/// Display values for the fee rows and estimated total in a bill breakdown.
///
/// Values are supplied by the caller so the presentation can later receive
/// them from another data source without depending on demo data.
class BillFeesBreakdownData {
  const BillFeesBreakdownData({
    required this.customerServiceTierNumber,
    required this.customerServiceFeeEgp,
    required this.municipalFeesEgp,
    required this.consumptionSubtotalEgp,
    required this.previousAccumulatedFeesEgp,
    required this.estimatedBillTotalEgp,
  });

  final int customerServiceTierNumber;
  final double customerServiceFeeEgp;
  final double municipalFeesEgp;
  final double consumptionSubtotalEgp;
  final double previousAccumulatedFeesEgp;
  final double estimatedBillTotalEgp;
}
