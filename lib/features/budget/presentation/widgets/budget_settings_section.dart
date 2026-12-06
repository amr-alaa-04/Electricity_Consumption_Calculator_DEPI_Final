import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/budget_settings.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class BudgetSettingsSection extends StatelessWidget {
  const BudgetSettingsSection({
    required this.l10n,
    required this.settings,
    required this.selectedCapEgp,
    required this.selectedBillingCycleStartDay,
    required this.enabledAlerts,
    required this.onCapChanged,
    required this.onBillingCycleStartDayChanged,
    required this.onAlertChanged,
    required this.onSavePressed,
    super.key,
  });

  final AppLocalizations l10n;
  final BudgetSettings settings;
  final double selectedCapEgp;
  final int selectedBillingCycleStartDay;
  final Map<BudgetAlertThreshold, bool> enabledAlerts;
  final ValueChanged<double> onCapChanged;
  final ValueChanged<int> onBillingCycleStartDayChanged;
  final void Function(BudgetAlertThreshold threshold, bool enabled) onAlertChanged;
  final VoidCallback onSavePressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LayoutBuilder(
        builder: (context, constraints) {
          final heading = Row(
            children: [
              Icon(Icons.tune, color: AppColorPalette.of(context).primary, size: 22),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: Text(
                  l10n.budgetSettingsTitle,
                  style: AppTypography.textTheme.titleLarge?.copyWith(
                    color: AppColorPalette.of(context).onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.small),
              _ActiveCycleBadge(label: l10n.budgetActiveCycleBadge),
            ],
          );
          if (constraints.maxWidth >= 360) return heading;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.tune, color: AppColorPalette.of(context).primary, size: 22),
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    child: Text(
                      l10n.budgetSettingsTitle,
                      style: AppTypography.textTheme.titleLarge?.copyWith(
                        color: AppColorPalette.of(context).onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.small),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: _ActiveCycleBadge(label: l10n.budgetActiveCycleBadge),
              ),
            ],
          );
        },
      ),
      const SizedBox(height: AppSpacing.medium),
      AppSurfaceCard(
        key: const ValueKey('budget-settings-card'),
        padding: const EdgeInsets.all(AppSpacing.medium),
        borderRadius: const BorderRadius.all(AppShapeTokens.medium),
        elevation: 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildCapControls(context),
            const SizedBox(height: AppSpacing.medium),
            _buildBillingCycleOptions(context),
            const SizedBox(height: AppSpacing.medium),
            _buildAlertSettings(context),
            const SizedBox(height: AppSpacing.medium),
            AppButton(
              key: const ValueKey('budget-settings-save'),
              onPressed: onSavePressed,
              expand: true,
              leadingIcon: const Icon(Icons.check_circle_outline, size: 20),
              child: Flexible(
                child: Text(
                  l10n.budgetSettingsSaveButton,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildCapControls(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LayoutBuilder(
        builder: (context, constraints) {
          final label = Text(
            l10n.budgetMonthlyCapLabel,
            style: AppTypography.textTheme.labelLarge?.copyWith(
              color: AppColorPalette.of(context).onSurface,
              fontWeight: FontWeight.w600,
            ),
          );
          final hint = Text(
            l10n.budgetMaximumSpendingHint,
            textAlign: TextAlign.end,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: AppColorPalette.of(context).onSurfaceVariant,
            ),
          );
          if (constraints.maxWidth < 360) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                label,
                const SizedBox(height: AppSpacing.micro),
                hint,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: label),
              const SizedBox(width: AppSpacing.small),
              hint,
            ],
          );
        },
      ),
      const SizedBox(height: AppSpacing.small),
      Row(
        children: [
          AppIconButton(
            key: const ValueKey('budget-cap-decrement'),
            icon: const Icon(Icons.remove),
            tooltip: l10n.budgetDecreaseCap,
            backgroundColor: AppColorPalette.of(context).surfaceContainerHigh,
            foregroundColor: AppColorPalette.of(context).primary,
            onPressed: selectedCapEgp <= settings.minimumCapEgp
                ? null
                : () => onCapChanged(
                    (selectedCapEgp - settings.capStepEgp)
                        .clamp(settings.minimumCapEgp, settings.maximumCapEgp)
                        .toDouble(),
                  ),
          ),
          const SizedBox(width: AppSpacing.small),
          Expanded(
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
              decoration: BoxDecoration(
                color: AppColorPalette.of(context).surfaceContainerLowest,
                border: Border.all(color: AppColorPalette.of(context).outline),
                borderRadius: const BorderRadius.all(AppShapeTokens.medium),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedCapEgp.toStringAsFixed(0),
                      key: const ValueKey('budget-settings-current-cap'),
                      textAlign: TextAlign.center,
                      style: AppTypography.textTheme.titleLarge?.copyWith(
                        color: AppColorPalette.of(context).onSurface,
                        fontWeight: FontWeight.w500,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Text(
                    l10n.budgetCurrencyUnit,
                    style: AppTypography.textTheme.labelMedium?.copyWith(
                      color: AppColorPalette.of(context).onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.small),
          AppIconButton(
            key: const ValueKey('budget-cap-increment'),
            icon: const Icon(Icons.add),
            tooltip: l10n.budgetIncreaseCap,
            backgroundColor: AppColorPalette.of(context).surfaceContainerHigh,
            foregroundColor: AppColorPalette.of(context).primary,
            onPressed: selectedCapEgp >= settings.maximumCapEgp
                ? null
                : () => onCapChanged(
                    (selectedCapEgp + settings.capStepEgp)
                        .clamp(settings.minimumCapEgp, settings.maximumCapEgp)
                        .toDouble(),
                  ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.small),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.small,
        runSpacing: AppSpacing.small,
        children: [
          for (final preset in settings.capPresetsEgp)
            _BudgetCapPreset(
              amount: preset,
              selected: preset == selectedCapEgp,
              label: l10n.budgetAmountWithCurrency(preset.toStringAsFixed(0)),
              onTap: () => onCapChanged(preset),
            ),
        ],
      ),
    ],
  );

  Widget _buildBillingCycleOptions(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        l10n.budgetCycleStartLabel,
        style: AppTypography.textTheme.labelLarge?.copyWith(
          color: AppColorPalette.of(context).onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: AppSpacing.small),
      LayoutBuilder(
        builder: (context, constraints) {
          final spacing = AppSpacing.small;
          final tileWidth = (constraints.maxWidth - spacing) / 2;
          return Wrap(
            spacing: spacing,
            runSpacing: AppSpacing.small,
            children: [
              for (final day in settings.billingCycleStartDayOptions)
                SizedBox(
                  width: tileWidth,
                  child: _BillingCycleOption(
                    l10n: l10n,
                    day: day,
                    selected: day == selectedBillingCycleStartDay,
                    onTap: () => onBillingCycleStartDayChanged(day),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );

  Widget _buildAlertSettings(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        l10n.budgetAlertPreferencesTitle,
        style: AppTypography.textTheme.labelLarge?.copyWith(
          color: AppColorPalette.of(context).onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: AppSpacing.small),
      _alertTile(
        context: context,
        threshold: BudgetAlertThreshold.preventive80,
        title: l10n.budgetAlertPreventiveTitle,
        description: l10n.budgetAlertPreventiveDescription,
        icon: Icons.notifications_active_outlined,
        activeColor: Theme.of(context).brightness == Brightness.dark
            ? AppColorPalette.of(context).warning
            : const Color(0xFFD97706),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColorPalette.of(context).warningContainer
            : const Color(0x33FEF3C7),
      ),
      const SizedBox(height: AppSpacing.small),
      _alertTile(
        context: context,
        threshold: BudgetAlertThreshold.breach100,
        title: l10n.budgetAlertBreachTitle,
        description: l10n.budgetAlertBreachDescription,
        icon: Icons.error_outline,
        activeColor: AppColorPalette.of(context).error,
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColorPalette.of(context).errorContainerLow
            : const Color(0x33FEE2E2),
      ),
    ],
  );

  Widget _alertTile({
    required BuildContext context,
    required BudgetAlertThreshold threshold,
    required String title,
    required String description,
    required IconData icon,
    required Color activeColor,
    required Color backgroundColor,
  }) => Material(
    color: backgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(AppShapeTokens.medium),
    ),
    child: SwitchListTile(
      key: ValueKey('budget-alert-${threshold.name}'),
      value: enabledAlerts[threshold] ?? false,
      onChanged: (value) => onAlertChanged(threshold, value),
      activeTrackColor: activeColor.withValues(alpha: 0.65),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(AppShapeTokens.medium),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.small),
      secondary: Icon(icon, color: activeColor, size: 20),
      title: Text(
        title,
        style: AppTypography.textTheme.labelLarge?.copyWith(
          color: AppColorPalette.of(context).onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        description,
        style: AppTypography.textTheme.bodySmall?.copyWith(
          color: AppColorPalette.of(context).onSurfaceVariant,
        ),
      ),
    ),
  );
}

class _BudgetCapPreset extends StatelessWidget {
  const _BudgetCapPreset({
    required this.amount,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final double amount;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected
          ? AppColorPalette.of(context).secondaryContainer
          : AppColorPalette.of(context).surfaceContainer,
      borderRadius: const BorderRadius.all(AppShapeTokens.pill),
      child: InkWell(
        key: ValueKey('budget-cap-preset-${amount.toStringAsFixed(0)}'),
        borderRadius: const BorderRadius.all(AppShapeTokens.pill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.small + AppSpacing.micro,
            vertical: AppSpacing.micro + 2,
          ),
          child: Text(
            label,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: selected
                  ? AppColorPalette.of(context).onSecondaryContainer
                  : AppColorPalette.of(context).onSurface,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    ),
  );
}

class _ActiveCycleBadge extends StatelessWidget {
  const _ActiveCycleBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).surfaceContainer,
      borderRadius: BorderRadius.all(AppShapeTokens.pill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.micro,
      ),
      child: Text(
        label,
        style: AppTypography.textTheme.labelSmall?.copyWith(
          color: AppColorPalette.of(context).onSurfaceVariant,
        ),
      ),
    ),
  );
}

class _BillingCycleOption extends StatelessWidget {
  const _BillingCycleOption({
    required this.l10n,
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final AppLocalizations l10n;
  final int day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: AppColorPalette.of(context).surfaceContainerLow,
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
      child: InkWell(
        key: ValueKey('budget-cycle-day-$day'),
        borderRadius: const BorderRadius.all(AppShapeTokens.medium),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.small),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected
                    ? AppColorPalette.of(context).primary
                    : AppColorPalette.of(context).outline,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.budgetCycleDayTitle(day),
                      style: AppTypography.textTheme.labelLarge?.copyWith(
                        color: AppColorPalette.of(context).onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      day == 1
                          ? l10n.budgetCycleDayFirstDescription
                          : l10n.budgetCycleDayFifteenthDescription,
                      style: AppTypography.textTheme.bodySmall?.copyWith(
                        color: AppColorPalette.of(context).onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.micro),
              Icon(
                day == 1 ? Icons.calendar_today : Icons.event_repeat,
                color: AppColorPalette.of(context).secondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
