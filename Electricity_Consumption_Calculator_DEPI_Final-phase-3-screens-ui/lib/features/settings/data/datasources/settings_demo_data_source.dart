import '../../domain/entities/settings_dashboard_data.dart';

/// Supplies illustrative read-only account details for the Settings screen.
class SettingsDemoDataSource {
  const SettingsDemoDataSource();

  static const _data = SettingsDashboardData(
    profileInitials: 'أم',
    profileName: 'أحمد مصطفى',
    profileEmail: 'ahmed.m@example.com',
    isProfileVerified: true,
    defaultMeterNumber: '389201',
    isDefaultMeterActive: true,
    tariffEffectivePeriod: '2023/2024',
    activeTariffTier: 4,
    appVersion: '2.4.1',
  );

  Future<SettingsDashboardData> getDashboardData() async => _data;
}
