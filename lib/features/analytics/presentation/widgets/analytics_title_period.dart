import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class AnalyticsTitlePeriod extends StatelessWidget {
  const AnalyticsTitlePeriod({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.analyticsTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.textTheme.headlineSmall?.copyWith(
                color: AppColorPalette.of(context).primary,
              ),
            ),
            const SizedBox(height: AppSpacing.micro),
            Text(
              l10n.analyticsSubtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.textTheme.bodySmall?.copyWith(
                color: AppColorPalette.of(context).onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: AppSpacing.small),
      PopupMenuButton<String>(
        tooltip: l10n.analyticsSelectPeriod,
        initialValue: l10n.analyticsOctober2023,
        onSelected: (_) {},
        itemBuilder: (context) => [
          PopupMenuItem(
            value: l10n.analyticsOctober2023,
            child: Text(l10n.analyticsOctober2023),
          ),
        ],
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColorPalette.of(context).surfaceContainerLowest,
            borderRadius: const BorderRadius.all(AppShapeTokens.pill),
            border: Border.all(
              color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColorPalette.of(context).onSurface.withValues(alpha: 0.04),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.small + AppSpacing.micro,
              vertical: AppSpacing.small,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  size: 16,
                  color: AppColorPalette.of(context).primary,
                ),
                const SizedBox(width: AppSpacing.micro),
                Text(
                  l10n.analyticsOctober2023,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColorPalette.of(context).primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  size: 18,
                  color: AppColorPalette.of(context).primary,
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
