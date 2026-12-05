import 'package:electricity_consumption_calculator/features/tariff_management/domain/entities/tariff_tier.dart';
import 'package:electricity_consumption_calculator/features/tariff_management/tariff_management_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('provider returns the reference tariff values and immutable tiers', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final data = await container.read(tariffManagementDataProvider.future);

    expect(data.currentConsumptionKwh, 284);
    expect(data.activeTierNumber, 4);
    expect(data.totalTierCount, 7);
    expect(data.tiers, hasLength(6));
    expect(data.tiers[0].rateEgpPerKwh, 0.58);
    expect(data.tiers[3].rateEgpPerKwh, 1.25);
    expect(data.tiers[4].rateEgpPerKwh, 1.40);
    expect(data.tiers[5].tierNumbers, [6, 7]);
    expect(data.previousVersions, hasLength(2));
    expect(
      () => data.tiers.add(
        TariffTier(
          id: 'extra',
          tierNumbers: [8],
          rangeStartKwh: 651,
          rangeEndKwh: 700,
          rateEgpPerKwh: 1.50,
          isActive: false,
        ),
      ),
      throwsUnsupportedError,
    );
  });
}
