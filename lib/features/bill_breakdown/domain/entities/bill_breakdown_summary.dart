/// Summary values displayed by the Bill Breakdown screen.
final class BillBreakdownSummary {
  const BillBreakdownSummary({
    required this.activeTierNumber,
    required this.billingPeriodStart,
    required this.billingPeriodEnd,
    required this.billingPeriodDays,
    required this.estimatedTotalEgp,
    required this.usageKwh,
  });

  final int activeTierNumber;
  final DateTime billingPeriodStart;
  final DateTime billingPeriodEnd;
  final int billingPeriodDays;
  final double estimatedTotalEgp;
  final int usageKwh;
}
