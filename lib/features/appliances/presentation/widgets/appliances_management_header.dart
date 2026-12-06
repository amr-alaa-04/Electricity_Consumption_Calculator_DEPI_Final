import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class AppliancesManagementHeader extends StatelessWidget {
  const AppliancesManagementHeader({
    required this.l10n,
    required this.onBackPressed,
    required this.onAddPressed,
    super.key,
  });

  final AppLocalizations l10n;
  final VoidCallback onBackPressed;
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.gutter,
      vertical: AppSpacing.small,
    ),
    child: Row(
      children: [
        AppIconButton(
          icon: Transform.flip(
            flipX: Directionality.of(context) == TextDirection.rtl,
            child: const Icon(Icons.arrow_back),
          ),
          tooltip: l10n.appliancesBack,
          onPressed: onBackPressed,
          foregroundColor: AppColorPalette.of(context).primary,
        ),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.appliancesScreenTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.headlineSmall?.copyWith(
                  color: AppColorPalette.of(context).primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                l10n.appliancesScreenSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: AppColorPalette.of(context).onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.small),
        AppButton(
          key: const ValueKey('appliances-header-add'),
          onPressed: onAddPressed,
          leadingIcon: const Icon(Icons.add, size: 18),
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.small),
            backgroundColor: AppColorPalette.of(context).primaryContainer,
            foregroundColor: AppColorPalette.of(context).onPrimary,
            elevation: 1,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(AppShapeTokens.pill),
            ),
          ),
          child: Text(l10n.appliancesAddShort),
        ),
      ],
    ),
  );
}
