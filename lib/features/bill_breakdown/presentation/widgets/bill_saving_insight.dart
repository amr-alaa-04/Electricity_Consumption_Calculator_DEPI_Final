import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/bill_saving_insight_data.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class BillSavingInsight extends StatelessWidget {
  const BillSavingInsight({
    required this.l10n,
    required this.data,
    super.key,
  });

  final AppLocalizations l10n;
  final BillSavingInsightData data;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    key: const ValueKey('bill-saving-insight'),
    padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro + 2),
    backgroundColor: AppColorPalette.of(context).secondaryContainer.withValues(alpha: 0.3),
    borderColor: AppColorPalette.of(context).secondary.withValues(alpha: 0.2),
    borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    elevation: 0.5,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIconTile(
          icon: Icons.lightbulb,
          size: 48,
          iconSize: 24,
          backgroundColor: AppColorPalette.of(context).secondaryContainer,
          iconColor: AppColorPalette.of(context).primary,
          borderRadius: const BorderRadius.all(AppShapeTokens.medium),
          semanticLabel: l10n.billBreakdownSavingsTitle,
        ),
        const SizedBox(width: AppSpacing.small + AppSpacing.micro),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.billBreakdownSavingsTitle,
                style: AppTypography.textTheme.labelMedium?.copyWith(
                  color: AppColorPalette.of(context).primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.small),
              Text(
                l10n.billBreakdownSavingsDescription(
                  data.currentTierNumber,
                  data.suggestedReductionKwh,
                  data.targetTierNumber,
                  data.estimatedSavingsEgp,
                ),
                style: AppTypography.textTheme.bodySmall?.copyWith(
                  color: AppColorPalette.of(context).onSurface,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: AppSpacing.micro),
              Text(
                l10n.billBreakdownSavingsEstimateNote,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: AppColorPalette.of(context).onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
