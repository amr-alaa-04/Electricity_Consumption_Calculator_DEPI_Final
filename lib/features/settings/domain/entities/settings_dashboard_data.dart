/// Read-only profile and account values displayed on the Settings screen.
final class SettingsDashboardData {
  const SettingsDashboardData({
    required this.profileInitials,
    required this.profileName,
    required this.profileEmail,
    required this.isProfileVerified,
    required this.defaultMeterNumber,
    required this.isDefaultMeterActive,
    required this.tariffEffectivePeriod,
    required this.activeTariffTier,
    required this.appVersion,
  });

  final String profileInitials;
  final String profileName;
  final String profileEmail;
  final bool isProfileVerified;
  final String defaultMeterNumber;
  final bool isDefaultMeterActive;
  final String tariffEffectivePeriod;
  final int activeTariffTier;
  final String appVersion;
}
