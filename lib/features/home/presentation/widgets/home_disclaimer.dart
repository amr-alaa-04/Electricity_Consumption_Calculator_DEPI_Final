import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class HomeDisclaimer extends StatelessWidget {
  const HomeDisclaimer({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro),
    backgroundColor: AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.6),
    borderColor: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.4),
    borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    elevation: 0,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline, color: AppColorPalette.of(context).secondary, size: 20),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${l10n.homeDisclaimerTitle} ',
                  style: TextStyle(
                    color: AppColorPalette.of(context).primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(text: l10n.homeDisclaimer),
              ],
            ),
            style: AppTypography.textTheme.bodySmall?.copyWith(
              color: AppColorPalette.of(context).onSurfaceVariant,
            ),
          ),
        ),
      ],
    ),
  );
}
