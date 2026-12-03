import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class SettingsHeader extends StatelessWidget {
  const SettingsHeader({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColorPalette.of(context).surface,
    elevation: 1,
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutter,
        vertical: AppSpacing.small,
      ),
      child: Row(
        children: [
          AppIconTile(
            icon: Icons.bolt,
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? AppColorPalette.of(context).secondary.withValues(alpha: 0.2)
                : const Color(0x669AF4D4),
            iconColor: AppColorPalette.of(context).primary,
            size: 40,
            iconSize: 22,
            borderRadius: BorderRadius.all(AppShapeTokens.pill),
          ),
          const SizedBox(width: AppSpacing.small),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.headlineSmall?.copyWith(
                    color: AppColorPalette.of(context).primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.settingsSubtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.labelMedium?.copyWith(
                    color: AppColorPalette.of(context).onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          AppIconButton(
            icon: Icon(Icons.notifications_none),
            tooltip: l10n.settingsNotificationsAction,
            onPressed: null,
            foregroundColor: AppColorPalette.of(context).onSurfaceVariant,
            iconSize: 24,
          ),
        ],
      ),
    ),
  );
}
