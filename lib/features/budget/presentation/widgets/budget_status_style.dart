import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/budget_status_scenario.dart';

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

  static BudgetStatusStyle forStatus(BudgetStatus status) => switch (status) {
    BudgetStatus.normal => const BudgetStatusStyle(
      accent: AppColors.secondary,
      foreground: AppColors.onSecondaryContainer,
      iconBackground: AppColors.secondaryContainer,
      badgeBackground: AppColors.secondaryContainer,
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
