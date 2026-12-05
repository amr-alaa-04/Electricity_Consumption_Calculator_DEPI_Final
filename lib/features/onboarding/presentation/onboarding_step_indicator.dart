import 'package:flutter/material.dart';

import '../../../core/theme/app_shape_tokens.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class OnboardingStepIndicator extends StatelessWidget {
  const OnboardingStepIndicator({
    required this.active,
    this.activeColor,
    super.key,
  });

  final bool active;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 300),
    width: active ? 32 : 8,
    height: 8,
    decoration: BoxDecoration(
      color: active
          ? activeColor ??
                (Theme.of(context).brightness == Brightness.dark
                    ? AppColorPalette.of(context).primary
                    : AppColorPalette.of(context).primaryContainer)
          : AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.5),
      borderRadius: const BorderRadius.all(AppShapeTokens.pill),
    ),
  );
}
