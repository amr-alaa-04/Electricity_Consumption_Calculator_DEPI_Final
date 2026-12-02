import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/appliance_consumption.dart';

abstract final class AnalyticsApplianceStyle {
  static String localizedName(
    AppLocalizations l10n,
    AnalyticsApplianceType type,
  ) => switch (type) {
    AnalyticsApplianceType.livingRoomAirConditioner => l10n.analyticsApplianceLivingRoomAc,
    AnalyticsApplianceType.refrigerator => l10n.analyticsApplianceRefrigerator,
    AnalyticsApplianceType.waterHeater => l10n.analyticsApplianceWaterHeater,
    AnalyticsApplianceType.washingMachine => l10n.analyticsApplianceWashingMachine,
    AnalyticsApplianceType.lightingAndTv => l10n.analyticsApplianceLightingTv,
  };

  static IconData icon(AnalyticsApplianceType type) => switch (type) {
    AnalyticsApplianceType.livingRoomAirConditioner => Icons.ac_unit,
    AnalyticsApplianceType.refrigerator => Icons.kitchen_outlined,
    AnalyticsApplianceType.waterHeater => Icons.water_drop_outlined,
    AnalyticsApplianceType.washingMachine => Icons.local_laundry_service_outlined,
    AnalyticsApplianceType.lightingAndTv => Icons.tv_outlined,
  };

  static Color chartColor(AnalyticsApplianceType type) => switch (type) {
    AnalyticsApplianceType.livingRoomAirConditioner => AppColors.primaryContainer,
    AnalyticsApplianceType.refrigerator => AppColors.secondary,
    AnalyticsApplianceType.waterHeater => AppColors.secondaryFixedDim,
    AnalyticsApplianceType.washingMachine => AppColors.secondaryContainer,
    AnalyticsApplianceType.lightingAndTv => AppColors.tertiaryFixedDim,
  };

  static Color iconBackground(AnalyticsApplianceType type) =>
      type == AnalyticsApplianceType.livingRoomAirConditioner
      ? AppColors.primaryContainer
      : AppColors.surfaceContainerHigh;

  static Color iconForeground(AnalyticsApplianceType type) =>
      type == AnalyticsApplianceType.livingRoomAirConditioner
      ? AppColors.onPrimary
      : AppColors.secondary;
}
