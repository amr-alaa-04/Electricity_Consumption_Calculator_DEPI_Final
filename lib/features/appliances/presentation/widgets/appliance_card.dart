import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/appliance.dart';
import '../../domain/entities/appliance_category.dart';

class ApplianceCard extends StatelessWidget {
  const ApplianceCard({
    required this.l10n,
    required this.appliance,
    required this.onEditPressed,
    super.key,
  });

  final AppLocalizations l10n;
  final Appliance appliance;
  final VoidCallback onEditPressed;

  @override
  Widget build(BuildContext context) {
    final warning = appliance.warningMessage != null;

    return AppSurfaceCard(
      key: ValueKey('appliance-card-${appliance.id}'),
      padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro),
      borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
      borderColor: warning ? AppColors.error.withValues(alpha: 0.35) : null,
      elevation: warning ? 0.8 : 0.6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIconTile(
                icon: _iconFor(appliance.id),
                size: 44,
                iconSize: 24,
                backgroundColor: warning
                    ? AppColors.errorContainer.withValues(alpha: 0.45)
                    : AppColors.surfaceContainer,
                iconColor: warning ? AppColors.error : AppColors.primary,
                borderRadius: const BorderRadius.all(AppShapeTokens.medium),
              ),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: _ApplianceDetails(l10n: l10n, appliance: appliance),
              ),
              const SizedBox(width: AppSpacing.micro),
              _ApplianceActions(l10n: l10n, onEditPressed: onEditPressed),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          Divider(color: AppColors.outlineVariant.withValues(alpha: 0.35), height: 1),
          const SizedBox(height: AppSpacing.small),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.small,
            runSpacing: AppSpacing.micro,
            children: [
              Text(
                l10n.appliancesMonthlyUsage(
                  appliance.monthlyConsumptionKwh.toStringAsFixed(1),
                ),
                style: AppTypography.textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                l10n.appliancesMonthlyCost(
                  appliance.monthlyEstimatedCostEgp.toStringAsFixed(2),
                ),
                style: AppTypography.textTheme.bodyMedium?.copyWith(
                  color: warning ? AppColors.error : AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String id) => switch (id) {
    'appliance-living-room-ac' => Icons.ac_unit,
    'appliance-refrigerator' => Icons.kitchen_outlined,
    'appliance-water-heater' => Icons.water_drop_outlined,
    'appliance-washing-machine' => Icons.local_laundry_service_outlined,
    'appliance-lighting-smart-tvs' => Icons.tv_outlined,
    _ => Icons.electrical_services_outlined,
  };
}

class _ApplianceDetails extends StatelessWidget {
  const _ApplianceDetails({required this.l10n, required this.appliance});

  final AppLocalizations l10n;
  final Appliance appliance;

  @override
  Widget build(BuildContext context) {
    final name = _localizedName(l10n, appliance);
    final specification = _localizedSpecification(l10n, appliance);
    final usage = _localizedUsage(l10n, appliance);
    final warning = appliance.warningMessage == null ? null : l10n.appliancesWaterHeaterWarning;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.small,
          runSpacing: AppSpacing.micro,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 210),
              child: Text(
                name,
                style: AppTypography.textTheme.headlineSmall?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (appliance.efficiencyLabel case final label?)
              _EfficiencyBadge(l10n: l10n, label: label, warning: warning != null),
          ],
        ),
        const SizedBox(height: AppSpacing.micro),
        Wrap(
          spacing: AppSpacing.micro,
          runSpacing: AppSpacing.micro,
          children: [
            Text(
              _categoryName(l10n, appliance.category),
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: AppColors.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (specification != null)
              Text(
                '• $specification',
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            Text(
              '• ${l10n.appliancesPowerWatts(appliance.ratedPowerWatts.toStringAsFixed(0))}',
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.micro),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              warning == null ? _usageIcon(appliance.id) : Icons.timer_outlined,
              size: 15,
              color: warning == null ? AppColors.outline : AppColors.error,
            ),
            const SizedBox(width: AppSpacing.micro),
            Expanded(
              child: Text(
                warning ?? usage ?? '',
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: warning == null ? AppColors.outline : AppColors.error,
                ),
              ),
            ),
          ],
        ),
        if (warning != null) ...[
          const SizedBox(height: AppSpacing.micro),
          _WarningBadge(l10n: l10n),
        ],
      ],
    );
  }
}

class _EfficiencyBadge extends StatelessWidget {
  const _EfficiencyBadge({
    required this.l10n,
    required this.label,
    required this.warning,
  });

  final AppLocalizations l10n;
  final String label;
  final bool warning;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: warning ? AppColors.errorContainer : AppColors.surfaceContainerHigh,
      borderRadius: const BorderRadius.all(AppShapeTokens.small),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.micro,
      ),
      child: Text(
        l10n.appliancesEfficiencyLabel(label),
        style: AppTypography.textTheme.labelSmall?.copyWith(
          color: warning ? AppColors.onErrorContainer : AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _WarningBadge extends StatelessWidget {
  const _WarningBadge({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.errorContainer,
        borderRadius: BorderRadius.all(AppShapeTokens.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.small,
          vertical: AppSpacing.micro,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber_rounded, size: 14, color: AppColors.error),
            const SizedBox(width: AppSpacing.micro),
            Flexible(
              child: Text(
                l10n.appliancesWaterHeaterWarning,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: AppColors.onErrorContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ApplianceActions extends StatelessWidget {
  const _ApplianceActions({required this.l10n, required this.onEditPressed});

  final AppLocalizations l10n;
  final VoidCallback onEditPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.secondaryContainer,
          borderRadius: BorderRadius.all(AppShapeTokens.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.small,
            vertical: AppSpacing.micro,
          ),
          child: Text(
            l10n.appliancesStatusActive,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.micro),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.appliancesEditTooltip,
            foregroundColor: AppColors.outline,
            iconSize: 20,
            onPressed: onEditPressed,
          ),
          AppIconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: l10n.appliancesDeleteTooltip,
            foregroundColor: AppColors.outline,
            iconSize: 20,
            onPressed: () {},
          ),
        ],
      ),
    ],
  );
}

String _localizedName(AppLocalizations l10n, Appliance appliance) => switch (appliance.id) {
  'appliance-living-room-ac' => l10n.appliancesNameLivingRoomAc,
  'appliance-refrigerator' => l10n.appliancesNameRefrigerator,
  'appliance-water-heater' => l10n.appliancesNameWaterHeater,
  'appliance-washing-machine' => l10n.appliancesNameWashingMachine,
  'appliance-lighting-smart-tvs' => l10n.appliancesNameLightingAndTv,
  _ => appliance.name,
};

String? _localizedSpecification(AppLocalizations l10n, Appliance appliance) =>
    switch (appliance.id) {
      'appliance-living-room-ac' => l10n.appliancesSpecificationAc,
      'appliance-refrigerator' => l10n.appliancesSpecificationRefrigerator,
      'appliance-water-heater' => l10n.appliancesSpecificationWaterHeater,
      'appliance-washing-machine' => l10n.appliancesSpecificationWashingMachine,
      'appliance-lighting-smart-tvs' => l10n.appliancesSpecificationLightingAndTv,
      _ => appliance.specification,
    };

String? _localizedUsage(AppLocalizations l10n, Appliance appliance) => switch (appliance.id) {
  'appliance-living-room-ac' => l10n.appliancesUsageAc,
  'appliance-refrigerator' => l10n.appliancesUsageRefrigerator,
  'appliance-water-heater' => l10n.appliancesUsageWaterHeater,
  'appliance-washing-machine' => l10n.appliancesUsageWashingMachine,
  'appliance-lighting-smart-tvs' => l10n.appliancesUsageLightingAndTv,
  _ => appliance.usageDescription,
};

String _categoryName(AppLocalizations l10n, ApplianceCategory category) => switch (category) {
  ApplianceCategory.cooling => l10n.appliancesCategoryCooling,
  ApplianceCategory.heating => l10n.appliancesCategoryHeating,
  ApplianceCategory.refrigeration => l10n.appliancesCategoryRefrigeration,
  ApplianceCategory.lighting => l10n.appliancesCategoryLighting,
  ApplianceCategory.entertainment => l10n.appliancesCategoryEntertainment,
  ApplianceCategory.cooking => l10n.appliancesCategoryCooking,
  ApplianceCategory.waterPumps => l10n.appliancesCategoryWaterPumps,
  ApplianceCategory.other => l10n.appliancesCategoryOther,
};

IconData _usageIcon(String id) => switch (id) {
  'appliance-refrigerator' => Icons.all_inclusive,
  'appliance-washing-machine' => Icons.repeat,
  'appliance-water-heater' => Icons.timer_outlined,
  _ => Icons.schedule,
};
