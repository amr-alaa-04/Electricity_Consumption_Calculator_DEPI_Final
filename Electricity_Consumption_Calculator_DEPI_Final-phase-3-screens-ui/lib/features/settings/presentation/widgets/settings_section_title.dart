import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class SettingsSectionTitle extends StatelessWidget {
  const SettingsSectionTitle({
    required this.icon,
    required this.title,
    super.key,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Row(
      children: [
        Icon(icon, color: AppColorPalette.of(context).primary, size: 18),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            style: AppTypography.textTheme.labelLarge?.copyWith(
              color: AppColorPalette.of(context).primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}
