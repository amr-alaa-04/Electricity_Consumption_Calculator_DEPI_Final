/// How a meter reading was entered into the application.
enum ReadingInputMethod { manual, voice, cameraOcr, simulator }

/// A historical meter reading and the bill details associated with it.
///
/// This domain entity contains typed values only and has no Flutter or storage
/// dependencies.
final class ReadingRecord {
  const ReadingRecord({
    required this.id,
    required this.meterId,
    required this.currentReading,
    required this.readingDate,
    required this.billingCycle,
    required this.previousReading,
    required this.previousReadingDate,
    required this.consumptionDifference,
    required this.estimatedBillCostEgp,
    required this.tariffTier,
    required this.inputMethod,
    this.averageDailyConsumptionKwh,
    this.additionalFeesEgp,
    this.ocrConfidencePercent,
    this.consumptionDecreasePercent,
    this.comparisonNote,
  }) : assert(id != ''),
       assert(meterId != ''),
       assert(currentReading >= 0),
       assert(previousReading >= 0),
       assert(consumptionDifference >= 0),
       assert(estimatedBillCostEgp >= 0),
       assert(tariffTier > 0),
       assert(
         ocrConfidencePercent == null || (ocrConfidencePercent >= 0 && ocrConfidencePercent <= 100),
       );

  /// Stable identifier used to target a record for actions such as editing.
  final String id;

  /// Meter identifier or meter number associated with this reading.
  final String meterId;

  /// Meter value captured for this record, in kWh.
  final double currentReading;

  final DateTime readingDate;

  /// Billing cycle label, for example `10/2023`.
  final String billingCycle;

  final double previousReading;
  final DateTime previousReadingDate;
  final double consumptionDifference;
  final double estimatedBillCostEgp;
  final int tariffTier;
  final ReadingInputMethod inputMethod;
  final double? averageDailyConsumptionKwh;
  final double? additionalFeesEgp;
  final double? ocrConfidencePercent;
  final double? consumptionDecreasePercent;
  final String? comparisonNote;
}
