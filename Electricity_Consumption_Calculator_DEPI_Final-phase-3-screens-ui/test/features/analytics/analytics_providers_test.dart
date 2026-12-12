import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:electricity_consumption_calculator/features/analytics/analytics_providers.dart';
import 'package:electricity_consumption_calculator/features/analytics/data/repositories/demo_analytics_repository.dart';
import 'package:electricity_consumption_calculator/features/analytics/domain/repositories/analytics_repository.dart';

void main() {
  test('providers expose the repository-backed analytics demo data', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      container.read(analyticsRepositoryProvider),
      isA<DemoAnalyticsRepository>(),
    );
    expect(
      container.read(analyticsRepositoryProvider),
      isA<AnalyticsRepository>(),
    );

    final data = await container.read(analyticsDashboardDataProvider.future);

    expect(data.summary.estimatedBalanceEgp, 446.55);
    expect(data.dailyConsumption, hasLength(7));
    expect(data.applianceBreakdown.appliances, hasLength(5));
    expect(data.savingsSimulatorTeaser.potentialMonthlySavingsEgp, 95);
  });
}
