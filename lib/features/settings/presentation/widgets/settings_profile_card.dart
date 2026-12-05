import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/settings_dashboard_data.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class SettingsProfileCard extends StatelessWidget {
  const SettingsProfileCard({
    required this.l10n,
    required this.data,
    super.key,
  });

  final AppLocalizations l10n;
  final SettingsDashboardData data;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    key: const ValueKey('settings-profile-card'),
    padding: const EdgeInsets.all(AppSpacing.medium),
    borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
    borderColor: AppColorPalette.of(context).primary.withValues(alpha: 0.1),
    elevation: 1,
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  _Avatar(initials: data.profileInitials),
                  const SizedBox(width: AppSpacing.small + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.profileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.textTheme.headlineSmall?.copyWith(
                            color: AppColorPalette.of(context).primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          data.profileEmail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.textTheme.labelMedium?.copyWith(
                            color: AppColorPalette.of(context).onSurfaceVariant,
                          ),
                        ),
                        if (data.isProfileVerified)
                          Container(
                            margin: const EdgeInsets.only(top: AppSpacing.micro),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.small,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColorPalette.of(context).secondaryContainer.withValues(
                                alpha: 0.5,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppShapeTokens.pill.x,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified,
                                  size: 14,
                                  color: AppColorPalette.of(context).secondary,
                                ),
                                const SizedBox(width: AppSpacing.micro),
                                Flexible(
                                  child: Text(
                                    l10n.settingsProfileVerified,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.textTheme.labelSmall?.copyWith(
                                      color: AppColorPalette.of(context).secondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            Tooltip(
              message: l10n.settingsEditProfile,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColorPalette.of(context).surfaceContainer,
                  borderRadius: BorderRadius.circular(AppShapeTokens.medium.x),
                ),
                child: Icon(Icons.edit_note, color: AppColorPalette.of(context).primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.medium),
        Divider(
          height: 1,
          color: AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.7),
        ),
        const SizedBox(height: AppSpacing.small),
        Row(
          children: [
            Expanded(
              child: _QuickInfoTile(
                icon: Icons.electric_meter_outlined,
                label: l10n.settingsDefaultMeterLabel,
                value: l10n.settingsDefaultMeterName,
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            Expanded(
              child: _QuickInfoTile(
                icon: Icons.payments_outlined,
                label: l10n.settingsBillingSystemLabel,
                value: l10n.settingsBillingSystemValue,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 56,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColorPalette.of(context).primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              initials,
              style: AppTypography.textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColorPalette.of(context).onPrimaryContainer
                    : AppColorPalette.of(context).onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        PositionedDirectional(
          end: 0,
          bottom: 0,
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: AppColorPalette.of(context).secondary,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColorPalette.of(context).surfaceContainerLowest,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _QuickInfoTile extends StatelessWidget {
  const _QuickInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 64),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).surfaceContainerLow.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(AppShapeTokens.medium.x),
    ),
    child: Row(
      children: [
        Icon(icon, color: AppColorPalette.of(context).primary, size: 20),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: AppColorPalette.of(context).onSurfaceVariant,
                ),
              ),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.labelMedium?.copyWith(
                  color: AppColorPalette.of(context).primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
