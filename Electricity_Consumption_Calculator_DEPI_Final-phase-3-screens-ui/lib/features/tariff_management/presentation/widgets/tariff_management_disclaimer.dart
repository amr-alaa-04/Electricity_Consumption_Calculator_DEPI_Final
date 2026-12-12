import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class TariffManagementDisclaimer extends StatelessWidget {
  const TariffManagementDisclaimer({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    backgroundColor: AppColorPalette.of(context).surfaceContainerHigh,
    borderRadius: const BorderRadius.all(AppShapeTokens.large),
    elevation: 1,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIconTile(
          icon: Icons.info_outline,
          size: 40,
          iconSize: 20,
          backgroundColor: AppColorPalette.of(context).secondary.withValues(alpha: 0.15),
          iconColor: AppColorPalette.of(context).secondary,
          borderRadius: const BorderRadius.all(AppShapeTokens.pill),
        ),
        const SizedBox(width: AppSpacing.small + AppSpacing.micro),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.tariffManagementDisclaimerTitle,
                style: AppTypography.textTheme.titleSmall?.copyWith(
                  color: AppColorPalette.of(context).primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.micro),
              Text(
                l10n.tariffManagementDisclaimerBody,
                style: AppTypography.textTheme.bodySmall?.copyWith(
                  color: AppColorPalette.of(context).onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
