/// Display-ready tariff tier data shared by the data source and presentation.
///
/// Values are supplied by the active data source; the UI does not derive them.
enum BillTariffTierStatus { completed, active, upcoming }

final class BillTariffTier {
  const BillTariffTier({
    required this.tierNumber,
    required this.rangeStartKwh,
    required this.rangeEndKwh,
    required this.allocatedKwh,
    required this.capacityKwh,
    required this.rateEgpPerKwh,
    required this.costEgp,
    required this.progress,
    required this.status,
    this.remainingKwh,
  }) : assert(tierNumber > 0),
       assert(rangeStartKwh >= 0),
       assert(rangeEndKwh >= rangeStartKwh),
       assert(allocatedKwh >= 0),
       assert(capacityKwh >= 0),
       assert(progress >= 0 && progress <= 1);

  final int tierNumber;
  final double rangeStartKwh;
  final double rangeEndKwh;
  final double allocatedKwh;
  final double capacityKwh;
  final double rateEgpPerKwh;
  final double costEgp;
  final double progress;
  final BillTariffTierStatus status;
  final double? remainingKwh;
}
