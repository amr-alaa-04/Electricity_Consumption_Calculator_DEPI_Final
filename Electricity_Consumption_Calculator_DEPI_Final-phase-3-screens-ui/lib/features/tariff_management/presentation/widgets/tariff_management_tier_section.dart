import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/tariff_tier.dart';
import 'tariff_management_tier_card.dart';
import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class TariffManagementTierSection extends StatelessWidget {
  const TariffManagementTierSection({
    required this.l10n,
    required this.tierCount,
    required this.tiers,
    super.key,
  });

  final AppLocalizations l10n;
  final int tierCount;
  final List<TariffTier> tiers;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          AppIconTile(
            icon: Icons.layers_outlined,
            size: 28,
            iconSize: 20,
            backgroundColor: Colors.transparent,
            iconColor: AppColorPalette.of(context).primary,
          ),
          const SizedBox(width: AppSpacing.micro),
          Expanded(
            child: Text(
              l10n.tariffManagementTiersTitle,
              style: AppTypography.textTheme.titleSmall?.copyWith(
                color: AppColorPalette.of(context).primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColorPalette.of(context).surfaceContainer,
              borderRadius: const BorderRadius.all(AppShapeTokens.pill),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.small,
                vertical: AppSpacing.micro,
              ),
              child: Text(
                l10n.tariffManagementTierCountTemplate(tierCount),
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: AppColorPalette.of(context).onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.small),
      for (var index = 0; index < tiers.length; index++) ...[
        if (index > 0) const SizedBox(height: AppSpacing.small),
        TariffManagementTierCard(l10n: l10n, tier: tiers[index]),
      ],
    ],
  );
}
