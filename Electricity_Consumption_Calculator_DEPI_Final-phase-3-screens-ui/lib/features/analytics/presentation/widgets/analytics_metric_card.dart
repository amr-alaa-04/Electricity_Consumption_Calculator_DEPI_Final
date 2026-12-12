import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class AnalyticsMetricCard extends StatelessWidget {
  const AnalyticsMetricCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    this.trailingValue,
    super.key,
  });

  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final String? trailingValue;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro),
    borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    child: SizedBox(
      height: 78,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColorPalette.of(context).onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.micro),
              Icon(icon, color: AppColorPalette.of(context).secondary, size: 16),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      value,
                      style: AppTypography.textTheme.headlineSmall?.copyWith(
                        color: AppColorPalette.of(context).primary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (trailingValue != null)
                      Text(
                        trailingValue!,
                        style: AppTypography.textTheme.labelSmall?.copyWith(
                          color: AppColorPalette.of(context).onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                unit,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: trailingValue == null
                      ? AppColorPalette.of(context).onSurfaceVariant
                      : AppColorPalette.of(context).secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
