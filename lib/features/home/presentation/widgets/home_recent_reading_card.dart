import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../controllers/home_dashboard_controller.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class HomeRecentReadingCard extends StatelessWidget {
  const HomeRecentReadingCard({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    key: const ValueKey('home-recent-reading-card'),
    padding: const EdgeInsets.all(AppSpacing.medium),
    borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
    elevation: 1,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final reading = Row(
          children: [
            AppIconTile(
              icon: Icons.push_pin_outlined,
              size: 40,
              iconSize: 20,
              backgroundColor: AppColorPalette.of(
                context,
              ).secondaryContainer.withValues(alpha: 0.4),
              iconColor: AppColorPalette.of(context).secondary,
              borderRadius: const BorderRadius.all(AppShapeTokens.medium),
            ),
            const SizedBox(width: AppSpacing.small),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeLastReading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColorPalette.of(context).onSurfaceVariant
                          : AppColorPalette.of(context).outline,
                    ),
                  ),
                  Obx(() {
                    final dash = Get.isRegistered<HomeDashboardController>()
                        ? Get.find<HomeDashboardController>()
                        : Get.put(HomeDashboardController());
                    return Text(
                      '${dash.latestMeterReading.value} ${l10n.homeEnergyUnit}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.textTheme.headlineSmall?.copyWith(
                        color: AppColorPalette.of(context).primary,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        );
        final date = DecoratedBox(
          decoration: BoxDecoration(
            color: AppColorPalette.of(context).surfaceContainer,
            borderRadius: const BorderRadius.all(AppShapeTokens.pill),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.small,
              vertical: AppSpacing.micro,
            ),
            child: Text(
              l10n.homeReadingDate,
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: AppColorPalette.of(context).onSurfaceVariant,
              ),
            ),
          ),
        );

        if (constraints.maxWidth < 320) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              reading,
              const SizedBox(height: AppSpacing.small),
              Align(alignment: AlignmentDirectional.centerEnd, child: date),
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: reading),
            const SizedBox(width: AppSpacing.small),
            date,
          ],
        );
      },
    ),
  );
}
