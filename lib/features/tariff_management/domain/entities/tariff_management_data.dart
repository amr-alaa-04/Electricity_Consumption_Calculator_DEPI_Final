import 'tariff_tier.dart';
import 'tariff_version.dart';

/// Read-only tariff configuration snapshot used by the management screen.
final class TariffManagementData {
  TariffManagementData({
    required this.effectiveDate,
    required this.currentConsumptionKwh,
    required this.activeTierNumber,
    required this.totalTierCount,
    required List<TariffTier> tiers,
    required List<TariffVersion> previousVersions,
  }) : tiers = List.unmodifiable(tiers),
       previousVersions = List.unmodifiable(previousVersions),
       assert(currentConsumptionKwh >= 0),
       assert(activeTierNumber > 0),
       assert(totalTierCount > 0);

  final DateTime effectiveDate;
  final int currentConsumptionKwh;
  final int activeTierNumber;
  final int totalTierCount;
  final List<TariffTier> tiers;
  final List<TariffVersion> previousVersions;
}
