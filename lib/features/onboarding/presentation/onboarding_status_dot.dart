import 'package:flutter/material.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class OnboardingStatusDot extends StatelessWidget {
  const OnboardingStatusDot({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColorPalette.of(context).primary
          : AppColorPalette.of(context).primaryContainer,
      shape: BoxShape.circle,
    ),
  );
}
