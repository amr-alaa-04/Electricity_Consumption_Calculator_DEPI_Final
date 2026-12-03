import 'package:flutter/material.dart';

import '../../domain/entities/budget_status_scenario.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

/// Presentation-only colors and icon for each sample budget scenario.
final class BudgetStatusStyle {
  const BudgetStatusStyle({
    required this.accent,
    required this.foreground,
    required this.iconBackground,
    required this.badgeBackground,
    required this.icon,
    required this.noteBackground,
    required this.noteIcon,
  });

  final Color accent;
  final Color foreground;
  final Color iconBackground;
  final Color badgeBackground;
  final IconData icon;
  final Color noteBackground;
  final IconData noteIcon;

  static BudgetStatusStyle forStatus(BuildContext context, BudgetStatus status) {
    final colors = AppColorPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return switch (status) {
        BudgetStatus.normal => BudgetStatusStyle(
          accent: colors.success,
          foreground: colors.success,
          iconBackground: colors.surfaceContainerHigh,
          badgeBackground: colors.surfaceContainerHigh,
          icon: Icons.check_circle_outline,
          noteBackground: colors.success.withValues(alpha: 0.16),
          noteIcon: Icons.thumb_up_outlined,
        ),
        BudgetStatus.warning => BudgetStatusStyle(
          accent: colors.warning,
          foreground: colors.onWarning,
          iconBackground: colors.warningContainer,
          badgeBackground: colors.warningContainer,
          icon: Icons.warning_amber_outlined,
          noteBackground: colors.warningContainer,
          noteIcon: Icons.speed,
        ),
        BudgetStatus.critical => BudgetStatusStyle(
          accent: colors.error,
          foreground: colors.onErrorContainerLow,
          iconBackground: colors.errorContainerLow,
          badgeBackground: colors.errorContainerLow,
          icon: Icons.error_outline,
          noteBackground: colors.errorContainerLow,
          noteIcon: Icons.report_outlined,
        ),
      };
    }
    return switch (status) {
      BudgetStatus.normal => BudgetStatusStyle(
        accent: colors.secondary,
        foreground: colors.onSecondaryContainer,
        iconBackground: colors.secondaryContainer,
        badgeBackground: colors.secondaryContainer,
        icon: Icons.check_circle_outline,
        noteBackground: Color(0x669AF4D4),
        noteIcon: Icons.thumb_up_outlined,
      ),
      BudgetStatus.warning => const BudgetStatusStyle(
        accent: Color(0xFFF59E0B),
        foreground: Color(0xFFB45309),
        iconBackground: Color(0xFFFEF3C7),
        badgeBackground: Color(0xFFFEF3C7),
        icon: Icons.warning_amber_outlined,
        noteBackground: Color(0x99FEF3C7),
        noteIcon: Icons.speed,
      ),
      BudgetStatus.critical => const BudgetStatusStyle(
        accent: Color(0xFFDC2626),
        foreground: Color(0xFFB91C1C),
        iconBackground: Color(0xFFFEE2E2),
        badgeBackground: Color(0xFFFEE2E2),
        icon: Icons.error_outline,
        noteBackground: Color(0x99FEE2E2),
        noteIcon: Icons.report_outlined,
      ),
    };
  }
}
