/// Display-ready progressive tariff tier information.
final class TariffTier {
  TariffTier({
    required this.id,
    required List<int> tierNumbers,
    required this.rangeStartKwh,
    required this.rangeEndKwh,
    required this.rateEgpPerKwh,
    required this.isActive,
    this.progressSharePercent,
    this.isAboveRange = false,
  }) : tierNumbers = List.unmodifiable(tierNumbers),
       assert(tierNumbers.isNotEmpty),
       assert(rateEgpPerKwh >= 0),
       assert(progressSharePercent == null || progressSharePercent >= 0);

  final String id;
  final List<int> tierNumbers;
  final int? rangeStartKwh;
  final int? rangeEndKwh;
  final double rateEgpPerKwh;
  final bool isActive;
  final int? progressSharePercent;
  final bool isAboveRange;
}
