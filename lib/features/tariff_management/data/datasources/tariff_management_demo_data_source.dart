import '../../domain/entities/tariff_management_data.dart';
import '../../domain/entities/tariff_tier.dart';
import '../../domain/entities/tariff_version.dart';

/// Illustrative sample values transcribed from the Screen 20 reference.
class TariffManagementDemoDataSource {
  const TariffManagementDemoDataSource();

  static final TariffManagementData _data = TariffManagementData(
    effectiveDate: DateTime(2023, 9, 1),
    currentConsumptionKwh: 284,
    activeTierNumber: 4,
    totalTierCount: 7,
    tiers: [
      TariffTier(
        id: '1',
        tierNumbers: [1],
        rangeStartKwh: 0,
        rangeEndKwh: 50,
        rateEgpPerKwh: 0.58,
        isActive: false,
        progressSharePercent: 14,
      ),
      TariffTier(
        id: '2',
        tierNumbers: [2],
        rangeStartKwh: 51,
        rangeEndKwh: 100,
        rateEgpPerKwh: 0.68,
        isActive: false,
        progressSharePercent: 14,
      ),
      TariffTier(
        id: '3',
        tierNumbers: [3],
        rangeStartKwh: 101,
        rangeEndKwh: 200,
        rateEgpPerKwh: 0.83,
        isActive: false,
        progressSharePercent: 28,
      ),
      TariffTier(
        id: '4',
        tierNumbers: [4],
        rangeStartKwh: 201,
        rangeEndKwh: 350,
        rateEgpPerKwh: 1.25,
        isActive: true,
        progressSharePercent: 24,
      ),
      TariffTier(
        id: '5',
        tierNumbers: [5],
        rangeStartKwh: 351,
        rangeEndKwh: 650,
        rateEgpPerKwh: 1.40,
        isActive: false,
        progressSharePercent: 20,
      ),
      TariffTier(
        id: '6-7',
        tierNumbers: [6, 7],
        rangeStartKwh: 651,
        rangeEndKwh: null,
        rateEgpPerKwh: 1.45,
        isActive: false,
        isAboveRange: true,
      ),
    ],
    previousVersions: [
      TariffVersion(
        id: 'reference-2022',
        kind: TariffVersionKind.reference,
        periodStart: DateTime(2022, 7),
        periodEnd: DateTime(2023, 8),
        tierCount: 7,
        minimumRateEgp: 0.48,
        maximumRateEgp: 1.45,
      ),
      TariffVersion(
        id: 'personal-2021',
        kind: TariffVersionKind.personal,
        year: 2021,
        tierCount: 5,
      ),
    ],
  );

  Future<TariffManagementData> getTariffManagementData() async => _data;
}
