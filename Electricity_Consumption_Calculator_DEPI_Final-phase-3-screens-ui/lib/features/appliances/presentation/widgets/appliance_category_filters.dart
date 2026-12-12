import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/appliance.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

/// Displays the reference filter controls; filtering is deferred until the
/// reference groups can be mapped unambiguously to appliance categories.
class ApplianceCategoryFilters extends StatelessWidget {
  const ApplianceCategoryFilters({
    required this.l10n,
    required this.appliances,
    super.key,
  });

  final AppLocalizations l10n;
  final List<Appliance> appliances;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('appliances-category-filter-scroll'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.micro),
      child: Row(
        children: [
          _FilterPill(label: l10n.appliancesFilterAll(appliances.length), selected: true),
          const SizedBox(width: AppSpacing.small),
          _FilterPill(label: l10n.appliancesFilterCoolingLabel),
          const SizedBox(width: AppSpacing.small),
          _FilterPill(label: l10n.appliancesFilterKitchenCooking),
          const SizedBox(width: AppSpacing.small),
          _FilterPill(label: l10n.appliancesFilterWaterLaundry),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({required this.label, this.selected = false});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: selected
          ? AppColorPalette.of(context).primary
          : AppColorPalette.of(context).surfaceContainer,
      borderRadius: const BorderRadius.all(AppShapeTokens.pill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.medium,
        vertical: AppSpacing.small,
      ),
      child: Text(
        label,
        style: AppTypography.textTheme.labelMedium?.copyWith(
          color: selected
              ? AppColorPalette.of(context).onPrimary
              : AppColorPalette.of(context).onSurfaceVariant,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    ),
  );
}
