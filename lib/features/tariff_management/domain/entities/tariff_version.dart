enum TariffVersionKind { reference, personal }

/// Historical tariff-version summary shown for context only.
final class TariffVersion {
  const TariffVersion({
    required this.id,
    required this.kind,
    required this.tierCount,
    this.periodStart,
    this.periodEnd,
    this.year,
    this.minimumRateEgp,
    this.maximumRateEgp,
  }) : assert(tierCount > 0);

  final String id;
  final TariffVersionKind kind;
  final int tierCount;
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final int? year;
  final double? minimumRateEgp;
  final double? maximumRateEgp;
}
