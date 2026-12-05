/// Illustrative saving suggestion displayed by the Bill Breakdown screen.
final class BillSavingInsightData {
  const BillSavingInsightData({
    required this.currentTierNumber,
    required this.targetTierNumber,
    required this.suggestedReductionKwh,
    required this.estimatedSavingsEgp,
  });

  final int currentTierNumber;
  final int targetTierNumber;
  final int suggestedReductionKwh;
  final int estimatedSavingsEgp;
}
