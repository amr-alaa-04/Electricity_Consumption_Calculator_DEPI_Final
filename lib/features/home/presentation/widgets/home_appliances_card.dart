import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../controllers/home_dashboard_controller.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class HomeAppliancesCard extends StatelessWidget {
  const HomeAppliancesCard({required this.l10n, this.onTap, super.key});

  final AppLocalizations l10n;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = AppSurfaceCard(
      key: const ValueKey('home-appliances-card'),
      padding: const EdgeInsets.all(AppSpacing.medium),
      borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.pie_chart_outline, color: AppColorPalette.of(context).secondary, size: 22),
            const SizedBox(width: AppSpacing.small),
            Expanded(
              child: Text(
                l10n.homeTopAppliances,
                style: AppTypography.textTheme.headlineSmall?.copyWith(
                  color: AppColorPalette.of(context).primary,
                ),
              ),
            ),
            Text(
              l10n.homeDetails,
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: AppColorPalette.of(context).secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.small),
        Obx(() {
          final dash = Get.isRegistered<HomeDashboardController>()
              ? Get.find<HomeDashboardController>()
              : Get.put(HomeDashboardController());
          final items = dash.topAppliances;
          if (items.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.medium),
              child: Text(
                Localizations.localeOf(context).languageCode == 'ar'
                    ? 'لا توجد أجهزة مضافة بعد. اضغط لإضافة جهازك الأول'
                    : 'No appliances added yet. Tap to add your first appliance',
                textAlign: TextAlign.center,
                style: AppTypography.textTheme.bodyMedium?.copyWith(
                  color: AppColorPalette.of(context).onSurfaceVariant,
                ),
              ),
            );
          }
          return Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.small),
                _applianceRow(
                  context,
                  icon: _iconForCategory(items[i].category),
                  name: items[i].name,
                  usage: '${items[i].hoursPerDay.toStringAsFixed(1)} hrs/day',
                  share: items[i].sharePercent,
                  energyKwh: items[i].energyKwh,
                ),
              ],
            ],
          );
        }),
      ],
    ),
    );
    if (onTap == null) return card;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: card,
      ),
    );
  }

  IconData _iconForCategory(String category) => switch (category) {
    'cooling' => Icons.ac_unit,
    'refrigeration' => Icons.kitchen_outlined,
    'heating' => Icons.water_drop_outlined,
    'lighting' => Icons.lightbulb_outline_rounded,
    'entertainment' => Icons.tv_outlined,
    'cooking' => Icons.microwave_outlined,
    _ => Icons.electrical_services_outlined,
  };

  Widget _applianceRow(
    BuildContext context, {
    required IconData icon,
    required String name,
    required String usage,
    required String share,
    required String energyKwh,
  }) => Container(
    padding: const EdgeInsets.all(AppSpacing.small),
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).surfaceContainer.withValues(alpha: 0.6),
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    ),
    child: Row(
      children: [
        AppIconTile(
          icon: icon,
          size: 40,
          iconSize: 22,
          backgroundColor: AppColorPalette.of(context).surfaceContainerLowest,
          iconColor: AppColorPalette.of(context).primary,
          borderRadius: const BorderRadius.all(AppShapeTokens.medium),
        ),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.labelLarge?.copyWith(
                  color: AppColorPalette.of(context).onSurface,
                ),
              ),
              Text(
                usage,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColorPalette.of(context).onSurfaceVariant
                      : AppColorPalette.of(context).outline,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.small),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              share,
              style: AppTypography.textTheme.titleLarge?.copyWith(
                color: AppColorPalette.of(context).primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '$energyKwh ${l10n.homeEnergyUnit}',
              textAlign: TextAlign.end,
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColorPalette.of(context).onSurfaceVariant
                    : AppColorPalette.of(context).outline,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
