import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../settings_control_selection.dart';
import 'settings_section_title.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class SettingsDisplayPreferencesSection extends StatelessWidget {
  const SettingsDisplayPreferencesSection({
    required this.l10n,
    required this.appearance,
    required this.enabled,
    required this.onAppearanceChanged,
    required this.locale,
    required this.onLocaleChanged,
    super.key,
  });

  final AppLocalizations l10n;
  final SettingsAppearanceSelection appearance;
  final bool enabled;
  final ValueChanged<SettingsAppearanceSelection> onAppearanceChanged;
  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SettingsSectionTitle(
        icon: Icons.palette_outlined,
        title: l10n.settingsAppearanceLanguageTitle,
      ),
      const SizedBox(height: AppSpacing.small),
      AppSurfaceCard(
        key: const ValueKey('settings-display-preferences-card'),
        padding: const EdgeInsets.all(AppSpacing.medium),
        borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
        borderColor: AppColorPalette.of(context).primary.withValues(alpha: 0.1),
        elevation: 1,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.settingsAppearanceMode,
                    style: AppTypography.textTheme.bodyMedium?.copyWith(
                      color: AppColorPalette.of(context).onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.small),
                Text(
                  _appearanceStatus(l10n, appearance),
                  textAlign: TextAlign.end,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColorPalette.of(context).secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.small),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColorPalette.of(context).surfaceContainerLow,
                border: Border.all(
                  color: AppColorPalette.of(context).primary.withValues(alpha: 0.05),
                ),
                borderRadius: BorderRadius.circular(AppShapeTokens.medium.x),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    _AppearanceOption(
                      value: SettingsAppearanceSelection.light,
                      selected: appearance == SettingsAppearanceSelection.light,
                      enabled: enabled,
                      icon: Icons.light_mode_outlined,
                      label: l10n.settingsAppearanceLight,
                      onSelected: onAppearanceChanged,
                    ),
                    _AppearanceOption(
                      value: SettingsAppearanceSelection.dark,
                      selected: appearance == SettingsAppearanceSelection.dark,
                      enabled: enabled,
                      icon: Icons.dark_mode_outlined,
                      label: l10n.settingsAppearanceDark,
                      onSelected: onAppearanceChanged,
                    ),
                    _AppearanceOption(
                      value: SettingsAppearanceSelection.system,
                      selected: appearance == SettingsAppearanceSelection.system,
                      enabled: enabled,
                      icon: Icons.brightness_auto,
                      label: l10n.settingsAppearanceSystem,
                      onSelected: onAppearanceChanged,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            Divider(
              height: 1,
              color: AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.7),
            ),
            const SizedBox(height: AppSpacing.medium),
            _PreferenceValueRow(
              icon: Icons.language,
              title: l10n.settingsLanguageLabel,
              subtitle: l10n.settingsLanguageDescription,
              value: locale.languageCode == 'ar'
                  ? l10n.settingsLanguageArabicEgypt
                  : l10n.settingsLanguageEnglishUs,
              trailing: PopupMenuButton<Locale>(
                key: const ValueKey('settings-language-selector'),
                tooltip: l10n.settingsLanguageLabel,
                initialValue: locale,
                enabled: enabled,
                onSelected: onLocaleChanged,
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: const Locale('ar', 'EG'),
                    child: Text(l10n.settingsLanguageArabicEgypt),
                  ),
                  PopupMenuItem(
                    value: const Locale('en', 'US'),
                    child: Text(l10n.settingsLanguageEnglishUs),
                  ),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(AppSpacing.micro),
                  child: Icon(Icons.expand_more, size: 18),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            Divider(
              height: 1,
              color: AppColorPalette.of(context).surfaceContainerHigh.withValues(alpha: 0.7),
            ),
            const SizedBox(height: AppSpacing.medium),
            _PreferenceValueRow(
              icon: Icons.price_change_outlined,
              title: l10n.settingsCurrencyDigitsTitle,
              subtitle: l10n.settingsCurrencyDigitsValue,
              trailing: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left
                    : Icons.chevron_right,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  String _appearanceStatus(
    AppLocalizations l10n,
    SettingsAppearanceSelection selection,
  ) => switch (selection) {
    SettingsAppearanceSelection.light => l10n.settingsLightModeActive,
    SettingsAppearanceSelection.dark => l10n.settingsDarkModeActive,
    SettingsAppearanceSelection.system => l10n.settingsSystemModeActive,
  };
}

class _AppearanceOption extends StatelessWidget {
  const _AppearanceOption({
    required this.value,
    required this.selected,
    required this.enabled,
    required this.icon,
    required this.label,
    required this.onSelected,
  });

  final SettingsAppearanceSelection value;
  final bool selected;
  final bool enabled;
  final IconData icon;
  final String label;
  final ValueChanged<SettingsAppearanceSelection> onSelected;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? AppColorPalette.of(context).surfaceContainerLowest : Colors.transparent,
        borderRadius: BorderRadius.circular(AppShapeTokens.standard.x),
        child: InkWell(
          key: ValueKey('settings-appearance-${value.name}'),
          borderRadius: BorderRadius.circular(AppShapeTokens.standard.x),
          onTap: enabled ? () => onSelected(value) : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 66),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppShapeTokens.standard.x),
              border: selected
                  ? Border.all(color: AppColorPalette.of(context).secondary.withValues(alpha: 0.2))
                  : null,
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppColorPalette.of(context).primary.withValues(alpha: 0.04),
                        blurRadius: 4,
                      ),
                    ]
                  : null,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.micro,
              vertical: AppSpacing.small,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected
                      ? AppColorPalette.of(context).primary
                      : AppColorPalette.of(context).onSurfaceVariant,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: selected
                        ? AppColorPalette.of(context).primary
                        : AppColorPalette.of(context).onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _PreferenceValueRow extends StatelessWidget {
  const _PreferenceValueRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.value,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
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
      if (value != null) ...[
        const SizedBox(width: AppSpacing.small),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.small,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AppColorPalette.of(context).surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppShapeTokens.medium.x),
              border: Border.all(color: AppColorPalette.of(context).primary.withValues(alpha: 0.1)),
            ),
            child: Text(
              value!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: AppColorPalette.of(context).primary,
              ),
            ),
          ),
        ),
      ],
      if (trailing != null) ...[
        const SizedBox(width: AppSpacing.micro),
        IconTheme(
          data: IconThemeData(color: AppColorPalette.of(context).onSurfaceVariant),
          child: trailing!,
        ),
      ],
    ],
  );
}
