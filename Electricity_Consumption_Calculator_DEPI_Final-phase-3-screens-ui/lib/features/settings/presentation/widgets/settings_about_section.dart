import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/settings_dashboard_data.dart';
import 'settings_section_title.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class SettingsAboutSection extends StatelessWidget {
  const SettingsAboutSection({
    required this.l10n,
    required this.data,
    super.key,
  });

  final AppLocalizations l10n;
  final SettingsDashboardData data;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SettingsSectionTitle(icon: Icons.info_outline, title: l10n.settingsAboutTitle),
      const SizedBox(height: AppSpacing.small),
      AppSurfaceCard(
        padding: EdgeInsets.zero,
        borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
        borderColor: AppColorPalette.of(context).primary.withValues(alpha: 0.1),
        elevation: 1,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.medium),
              decoration: BoxDecoration(
                color: AppColorPalette.of(context).surfaceContainerLow.withValues(alpha: 0.4),
                borderRadius: const BorderRadius.vertical(
                  top: AppShapeTokens.extraLarge,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.policy_outlined,
                    color: AppColorPalette.of(context).secondary,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: l10n.settingsDisclaimerTitle,
                            style: AppTypography.textTheme.bodySmall?.copyWith(
                              color: AppColorPalette.of(context).onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text: ' ${l10n.settingsDisclaimerBody}',
                            style: AppTypography.textTheme.bodySmall?.copyWith(
                              color: AppColorPalette.of(context).onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color: AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.7),
            ),
            _AboutRow(
              icon: Icons.security,
              title: l10n.settingsPrivacyTerms,
            ),
            Divider(
              height: 1,
              color: AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.7),
            ),
            _AboutRow(
              icon: Icons.help_center_outlined,
              title: l10n.settingsHelpSupport,
              subtitle: l10n.settingsHelpSupportDescription,
              trailing: data.appVersion,
            ),
          ],
        ),
      ),
    ],
  );
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.medium),
    child: Row(
      children: [
        AppIconTile(
          icon: icon,
          size: 36,
          iconSize: 19,
          backgroundColor: AppColorPalette.of(context).surfaceContainer,
        ),
        const SizedBox(width: AppSpacing.small + 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.textTheme.bodyMedium?.copyWith(
                  color: AppColorPalette.of(context).onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.bodySmall?.copyWith(
                    color: AppColorPalette.of(context).onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.small),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.small,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: AppColorPalette.of(context).surfaceContainer,
              borderRadius: BorderRadius.circular(AppShapeTokens.pill.x),
            ),
            child: Text(
              'v$trailing',
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: AppColorPalette.of(context).onSurfaceVariant,
              ),
            ),
          ),
        ],
        const SizedBox(width: 4),
        Icon(
          Directionality.of(context) == TextDirection.rtl
              ? Icons.chevron_left
              : Icons.chevron_right,
          color: AppColorPalette.of(context).onSurfaceVariant,
          size: 22,
        ),
      ],
    ),
  );
}
