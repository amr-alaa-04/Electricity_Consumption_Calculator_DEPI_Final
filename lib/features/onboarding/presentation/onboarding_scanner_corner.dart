import 'package:flutter/material.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class OnboardingScannerCorner extends StatelessWidget {
  const OnboardingScannerCorner({required this.top, required this.right, super.key});

  final bool top;
  final bool right;

  @override
  Widget build(BuildContext context) {
    final color = AppColorPalette.of(context).primaryContainer;
    return SizedBox(
      width: 16,
      height: 16,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: top ? BorderSide(color: color, width: 2) : BorderSide.none,
            bottom: top ? BorderSide.none : BorderSide(color: color, width: 2),
            right: right ? BorderSide(color: color, width: 2) : BorderSide.none,
            left: right ? BorderSide.none : BorderSide(color: color, width: 2),
          ),
        ),
      ),
    );
  }
}
