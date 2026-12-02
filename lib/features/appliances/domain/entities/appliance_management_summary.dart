/// Reference summary values shown above the Screen 29 appliance list.
///
/// These are supplied by the data source; the presentation layer does not
/// infer efficiency or allocate an individual bill total to an appliance.
final class ApplianceManagementSummary {
  const ApplianceManagementSummary({
    required this.activeApplianceCount,
    required this.efficiencyPercent,
    required this.totalMonthlyConsumptionKwh,
    required this.estimatedMonthlyCostEgp,
    required this.tariffTierNumber,
    required this.largestConsumerApplianceId,
    required this.largestConsumerSharePercent,
  }) : assert(activeApplianceCount >= 0),
       assert(efficiencyPercent >= 0 && efficiencyPercent <= 100),
       assert(totalMonthlyConsumptionKwh >= 0),
       assert(estimatedMonthlyCostEgp >= 0),
       assert(tariffTierNumber > 0),
       assert(largestConsumerApplianceId != ''),
       assert(largestConsumerSharePercent >= 0 && largestConsumerSharePercent <= 100);

  final int activeApplianceCount;
  final int efficiencyPercent;
  final double totalMonthlyConsumptionKwh;
  final double estimatedMonthlyCostEgp;
  final int tariffTierNumber;
  final String largestConsumerApplianceId;
  final int largestConsumerSharePercent;
}
