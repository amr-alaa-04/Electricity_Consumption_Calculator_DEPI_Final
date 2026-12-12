import '../../domain/entities/appliance.dart';
import '../../domain/entities/appliance_category.dart';
import '../../domain/entities/appliance_dashboard_data.dart';
import '../../domain/entities/appliance_management_summary.dart';

/// Supplies illustrative appliance profiles from the Screen 29 reference.
class ApplianceDemoDataSource {
  const ApplianceDemoDataSource();

  static final List<Appliance> _appliances = List.unmodifiable([
    Appliance(
      id: 'appliance-living-room-ac',
      name: 'Living-room AC',
      category: ApplianceCategory.cooling,
      ratedPowerWatts: 1500,
      operatingHoursPerDay: 8,
      operatingDaysPerMonth: 30,
      monthlyConsumptionKwh: 143.6,
      monthlyEstimatedCostEgp: 203.90,
      usageDescription: '8 hours daily (240 hours/month)',
      efficiencyLabel: 'B',
      specification: '1.5 HP',
    ),
    Appliance(
      id: 'appliance-refrigerator',
      name: 'Refrigerator',
      category: ApplianceCategory.refrigeration,
      ratedPowerWatts: 300,
      operatingHoursPerDay: 24,
      monthlyConsumptionKwh: 88.9,
      monthlyEstimatedCostEgp: 126.20,
      usageDescription: 'Continuous operation (24-hour cycling)',
      efficiencyLabel: 'A+',
      specification: 'No-frost, energy-saving',
    ),
    Appliance(
      id: 'appliance-water-heater',
      name: 'Water heater',
      category: ApplianceCategory.heating,
      ratedPowerWatts: 1200,
      operatingHoursPerDay: 2,
      monthlyConsumptionKwh: 47.8,
      monthlyEstimatedCostEgp: 67.90,
      usageDescription: '2 hours daily (timer)',
      efficiencyLabel: 'D',
      specification: '50 L capacity',
      warningMessage: 'High consumption in winter',
    ),
    Appliance(
      id: 'appliance-washing-machine',
      name: 'Washing machine',
      category: ApplianceCategory.other,
      ratedPowerWatts: 500,
      monthlyConsumptionKwh: 34.2,
      monthlyEstimatedCostEgp: 48.55,
      usageDescription: '4 cycles weekly (2 hours per cycle)',
      efficiencyLabel: 'A',
      specification: '7 kg load',
    ),
    Appliance(
      id: 'appliance-lighting-smart-tvs',
      name: 'Lighting and smart TVs',
      category: ApplianceCategory.lighting,
      ratedPowerWatts: 180,
      operatingHoursPerDay: 6,
      monthlyConsumptionKwh: 27.5,
      monthlyEstimatedCostEgp: 38.95,
      usageDescription: '6 hours daily',
      efficiencyLabel: 'A++',
      specification: 'Smart LED + 55-inch TV',
    ),
  ]);

  static final ApplianceDashboardData _dashboardData = ApplianceDashboardData(
    appliances: _appliances,
    summary: const ApplianceManagementSummary(
      activeApplianceCount: 5,
      efficiencyPercent: 84,
      totalMonthlyConsumptionKwh: 342,
      estimatedMonthlyCostEgp: 485.50,
      tariffTierNumber: 4,
      largestConsumerApplianceId: 'appliance-living-room-ac',
      largestConsumerSharePercent: 42,
    ),
  );

  Future<ApplianceDashboardData> getDashboardData() async => _dashboardData;
}
