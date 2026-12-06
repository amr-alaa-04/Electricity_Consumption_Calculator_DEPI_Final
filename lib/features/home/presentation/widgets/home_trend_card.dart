import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../controllers/home_dashboard_controller.dart';
import '../controllers/home_trend_controller.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class HomeTrendCard extends StatelessWidget {
  const HomeTrendCard({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<HomeTrendController>()) {
      HomeTrendBinding().dependencies();
    }
    final controller = Get.find<HomeTrendController>();

    return AppSurfaceCard(
      key: const ValueKey('home-trend-card'),
      padding: const EdgeInsets.all(AppSpacing.medium),
      borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final title = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeConsumptionRate,
                    style: AppTypography.textTheme.headlineSmall?.copyWith(
                      color: AppColorPalette.of(context).primary,
                    ),
                  ),
                  Text(
                    l10n.homeLastSevenDays,
                    style: AppTypography.textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColorPalette.of(context).onSurfaceVariant
                          : AppColorPalette.of(context).outline,
                    ),
                  ),
                ],
              );
              final filters = _trendFilters(context, controller, l10n);
              if (constraints.maxWidth < 360) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    title,
                    const SizedBox(height: AppSpacing.small),
                    filters,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: title),
                  const SizedBox(width: AppSpacing.small),
                  filters,
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.medium),
          RepaintBoundary(child: _chart(context, l10n)),
        ],
      ),
    );
  }

  Widget _trendFilters(
    BuildContext context,
    HomeTrendController controller,
    AppLocalizations l10n,
  ) => Container(
    padding: const EdgeInsets.all(AppSpacing.micro),
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).surfaceContainerHigh,
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _trendFilter(context, controller, 0, l10n.homeDaily),
        _trendFilter(context, controller, 1, l10n.homeWeekly),
        _trendFilter(context, controller, 2, l10n.homeMonthly),
      ],
    ),
  );

  Widget _trendFilter(
    BuildContext context,
    HomeTrendController controller,
    int index,
    String label,
  ) => Obx(() {
    final selected = controller.selectedTrend.value == index;
    return TextButton(
      key: ValueKey('home-trend-filter-$index'),
      onPressed: () => controller.selectTrend(index),
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.micro),
        foregroundColor: selected
            ? AppColorPalette.of(context).primary
            : AppColorPalette.of(context).onSurfaceVariant,
        backgroundColor: selected
            ? AppColorPalette.of(context).surfaceContainerLowest
            : Colors.transparent,
        textStyle: AppTypography.textTheme.labelSmall?.copyWith(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(AppShapeTokens.standard),
        ),
      ),
      child: Text(label),
    );
  });

  Widget _chart(BuildContext context, AppLocalizations l10n) {
    final dash = Get.isRegistered<HomeDashboardController>()
        ? Get.find<HomeDashboardController>()
        : Get.put(HomeDashboardController());
    return Obx(() {
      final points = dash.trendPoints;
      if (points.isEmpty) {
        return SizedBox(
          height: 96,
          child: Center(
            child: Text(
              Localizations.localeOf(context).languageCode == 'ar'
                  ? 'لا توجد قراءات استهلاك بعد'
                  : 'No consumption data yet',
              style: AppTypography.textTheme.bodyMedium?.copyWith(
                color: AppColorPalette.of(context).onSurfaceVariant,
              ),
            ),
          ),
        );
      }
    final days = [
      l10n.homeSaturday,
      l10n.homeSunday,
      l10n.homeMonday,
      l10n.homeTuesday,
      l10n.homeWednesday,
      l10n.homeThursday,
      l10n.homeToday,
    ];

    return SizedBox(
      height: 132,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < points.length; index++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.micro),
                child: Column(
                  children: [
                    SizedBox(
                      height: 16,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          points[index].value,
                          style: AppTypography.textTheme.labelSmall?.copyWith(
                            color: index == points.length - 1
                                ? AppColorPalette.of(context).primary
                                : Theme.of(context).brightness == Brightness.dark
                                ? AppColorPalette.of(context).onSurfaceVariant
                                : AppColorPalette.of(context).outline,
                            fontWeight: index == points.length - 1 ? FontWeight.w700 : null,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: 22,
                          height: points[index].barHeight,
                          decoration: BoxDecoration(
                            color: index == points.length - 1
                                ? AppColorPalette.of(context).primary
                                : AppColorPalette.of(
                                    context,
                                  ).secondaryFixedDim.withValues(alpha: 0.75),
                            borderRadius: const BorderRadius.vertical(
                              top: AppShapeTokens.standard,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 18,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          days[index],
                          maxLines: 1,
                          style: AppTypography.textTheme.labelSmall?.copyWith(
                            color: index == points.length - 1
                                ? AppColorPalette.of(context).primary
                                : AppColorPalette.of(context).onSurfaceVariant,
                            fontWeight: index == points.length - 1 ? FontWeight.w700 : null,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
    });
  }
}
