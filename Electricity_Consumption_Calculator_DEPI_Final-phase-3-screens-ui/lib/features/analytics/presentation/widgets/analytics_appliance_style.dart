import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/appliance_consumption.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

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

  static Color chartColor(BuildContext context, AnalyticsApplianceType type) {
    final palette = AppColorPalette.of(context);
    if (Theme.of(context).brightness == Brightness.dark) {
      return switch (type) {
        AnalyticsApplianceType.livingRoomAirConditioner => palette.primary,
        AnalyticsApplianceType.refrigerator => palette.success,
        AnalyticsApplianceType.waterHeater => palette.warning,
        AnalyticsApplianceType.washingMachine => palette.error,
        AnalyticsApplianceType.lightingAndTv => palette.onSurfaceVariant,
      };
    }

    return switch (type) {
      AnalyticsApplianceType.livingRoomAirConditioner => palette.primaryContainer,
      AnalyticsApplianceType.refrigerator => palette.secondary,
      AnalyticsApplianceType.waterHeater => palette.secondaryFixedDim,
      AnalyticsApplianceType.washingMachine => palette.secondaryContainer,
      AnalyticsApplianceType.lightingAndTv => palette.tertiaryFixedDim,
    };
  }

  static Color iconBackground(BuildContext context, AnalyticsApplianceType type) =>
      type == AnalyticsApplianceType.livingRoomAirConditioner
      ? AppColorPalette.of(context).primaryContainer
      : AppColorPalette.of(context).surfaceContainerHigh;

  static Color iconForeground(BuildContext context, AnalyticsApplianceType type) {
    final palette = AppColorPalette.of(context);
    if (type == AnalyticsApplianceType.livingRoomAirConditioner &&
        Theme.of(context).brightness == Brightness.dark) {
      return palette.onPrimaryContainer;
    }
    return type == AnalyticsApplianceType.livingRoomAirConditioner
        ? palette.onPrimary
        : palette.secondary;
  }
}
