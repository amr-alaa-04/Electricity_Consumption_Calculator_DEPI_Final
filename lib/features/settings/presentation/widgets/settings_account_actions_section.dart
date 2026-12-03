import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class SettingsAccountActionsSection extends StatelessWidget {
  const SettingsAccountActionsSection({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: AppSpacing.small,
      bottom: AppSpacing.large,
    ),
    child: Column(
      children: [
        Semantics(
          label: l10n.settingsLogout,
          child: Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              color: AppColorPalette.of(context).secondaryContainer.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(AppShapeTokens.large.x),
              border: Border.all(
                color: AppColorPalette.of(context).secondary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.logout, color: AppColorPalette.of(context).primary, size: 20),
                const SizedBox(width: AppSpacing.small),
                Text(
                  l10n.settingsLogout,
                  style: AppTypography.textTheme.titleLarge?.copyWith(
                    color: AppColorPalette.of(context).primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        Semantics(
          label: l10n.settingsDeleteAccount,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.small,
              vertical: AppSpacing.small + 2,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.delete_forever_outlined,
                  color: AppColorPalette.of(context).error,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.micro),
                Flexible(
                  child: Text(
                    l10n.settingsDeleteAccount,
                    textAlign: TextAlign.center,
                    style: AppTypography.textTheme.labelLarge?.copyWith(
                      color: AppColorPalette.of(context).error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
