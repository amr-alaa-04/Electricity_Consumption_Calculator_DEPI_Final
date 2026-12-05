import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/settings_dashboard_data.dart';
import 'settings_section_title.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class SettingsAccountPreferencesSection extends StatelessWidget {
  const SettingsAccountPreferencesSection({
    required this.l10n,
    required this.data,
    this.onTariffPressed,
    super.key,
  });

  final AppLocalizations l10n;
  final SettingsDashboardData data;
  final VoidCallback? onTariffPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SettingsSectionTitle(
        icon: Icons.tune,
        title: l10n.settingsAccountPreferencesTitle,
      ),
      const SizedBox(height: AppSpacing.small),
      AppSurfaceCard(
        padding: EdgeInsets.zero,
        borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
        borderColor: AppColorPalette.of(context).primary.withValues(alpha: 0.1),
        elevation: 1,
        child: Column(
          children: [
            _PreferenceRow(
              icon: Icons.speed,
              title: l10n.settingsLinkedMeters,
              subtitle: l10n.settingsMeterSummary(data.defaultMeterNumber),
              trailing: data.isDefaultMeterActive ? l10n.settingsActiveMeter : null,
            ),
            Divider(
              height: 1,
              color: AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.7),
            ),
            _PreferenceRow(
              key: const ValueKey('settings-tariff-preference'),
              icon: Icons.receipt_long,
              title: l10n.settingsTariffTitle,
              subtitle: l10n.settingsTariffSummary(data.tariffEffectivePeriod),
              trailing: l10n.settingsTariffTier(data.activeTariffTier),
              onTap: onTariffPressed,
            ),
          ],
        ),
      ),
    ],
  );
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.medium),
      child: Row(
        children: [
          AppIconTile(icon: icon, backgroundColor: AppColorPalette.of(context).surfaceContainer),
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
                Text(
                  subtitle,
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
            Flexible(
              child: Text(
                trailing!,
                textAlign: TextAlign.end,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: AppColorPalette.of(context).secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const SizedBox(width: 2),
          Icon(
            Directionality.of(context) == TextDirection.rtl
                ? Icons.chevron_left
                : Icons.chevron_right,
            color: AppColorPalette.of(context).onSurfaceVariant,
            size: 22,
          ),
        ],
      ),
    ),
  );
}
