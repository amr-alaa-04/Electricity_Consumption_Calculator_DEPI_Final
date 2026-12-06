import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class SettingsAccountActionsSection extends StatelessWidget {
  const SettingsAccountActionsSection({
    required this.l10n,
    this.onClearActiveMeterDataPressed,
    this.onLogoutPressed,
    super.key,
  });

  final AppLocalizations l10n;
  final VoidCallback? onClearActiveMeterDataPressed;
  final VoidCallback? onLogoutPressed;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.small,
        bottom: AppSpacing.large,
      ),
      child: Column(
        children: [
          if (onClearActiveMeterDataPressed != null) ...[
            OutlinedButton.icon(
              key: const ValueKey('settings-reset-sample-data'),
              onPressed: onClearActiveMeterDataPressed,
              icon: Icon(
                Icons.restore_rounded,
                size: 20,
                color: AppColorPalette.of(context).error,
              ),
              label: Text(
                isArabic
                    ? 'إعادة تعيين بيانات العداد النشط'
                    : 'Reset Active Meter Data',
                style: TextStyle(color: AppColorPalette.of(context).error),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                side: BorderSide(
                  color: AppColorPalette.of(context).error.withValues(alpha: 0.35),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppShapeTokens.large.x),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.small),
          ],
          if (onLogoutPressed != null)
            Semantics(
              label: l10n.settingsLogout,
              child: InkWell(
                key: const ValueKey('settings-logout-button'),
                onTap: onLogoutPressed,
                borderRadius: BorderRadius.circular(AppShapeTokens.large.x),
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
            ),
        ],
      ),
    );
  }
}
