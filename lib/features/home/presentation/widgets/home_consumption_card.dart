import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../controllers/home_dashboard_controller.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class HomeConsumptionCard extends StatelessWidget {
  const HomeConsumptionCard({required this.l10n, super.key});

  final AppLocalizations l10n;
  @override
  Widget build(BuildContext context) {
    final dash = Get.isRegistered<HomeDashboardController>()
        ? Get.find<HomeDashboardController>()
        : Get.put(HomeDashboardController());
    return LayoutBuilder(
    builder: (context, constraints) => Obx(() {
      final palette = AppColorPalette.of(context);
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final header = Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.small,
        runSpacing: AppSpacing.small,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.speed, color: palette.secondaryFixed, size: 22),
              const SizedBox(width: AppSpacing.small),
              Flexible(
                child: Text(
                  l10n.homeCurrentConsumption,
                  maxLines: 2,
                  softWrap: true,
                  style: AppTypography.textTheme.titleLarge?.copyWith(
                    color: palette.secondaryFixed,
                  ),
                ),
              ),
            ],
          ),
          _heroPill(
            context,
            l10n.homeCurrentTierTemplate(
              dash.tierStartKwh.value,
              dash.tierEndKwh.value,
            ),
          ),
        ],
      );

      return Container(
        padding: const EdgeInsets.all(AppSpacing.medium + AppSpacing.small),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    palette.primaryContainer,
                    palette.secondaryContainer,
                    palette.surfaceContainerHigh,
                  ]
                : [palette.primary, palette.primaryContainer, palette.secondary],
          ),
          borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
          border: Border.all(
            color: AppColorPalette.of(context).secondaryFixed.withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColorPalette.of(context).primary.withValues(alpha: 0.16),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            const SizedBox(height: AppSpacing.medium),
            if (constraints.maxWidth < 380)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _heroMetric(
                    context,
                    l10n.homeTotalEnergy,
                    dash.currentConsumptionKwh.value,
                    l10n.homeEnergyUnit,
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Divider(
                    color: isDark
                        ? palette.onSurface.withValues(alpha: 0.16)
                        : palette.onPrimary.withValues(alpha: 0.16),
                  ),
                  const SizedBox(height: AppSpacing.small),
                  _heroMetric(
                    context,
                    l10n.homeEstimatedBill,
                    dash.estimatedBillEgp.value,
                    l10n.homeCurrency,
                    accent: AppColorPalette.of(context).secondaryFixed,
                  ),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: _heroMetric(
                      context,
                      l10n.homeTotalEnergy,
                      dash.currentConsumptionKwh.value,
                      l10n.homeEnergyUnit,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 64,
                    margin: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
                    color: isDark
                        ? palette.onSurface.withValues(alpha: 0.16)
                        : palette.onPrimary.withValues(alpha: 0.16),
                  ),
                  Expanded(
                    child: _heroMetric(
                      context,
                      l10n.homeEstimatedBill,
                      dash.estimatedBillEgp.value,
                      l10n.homeCurrency,
                      accent: AppColorPalette.of(context).secondaryFixed,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.medium),
            Divider(
              color: isDark
                  ? palette.onSurface.withValues(alpha: 0.16)
                  : palette.onPrimary.withValues(alpha: 0.16),
            ),
            const SizedBox(height: AppSpacing.small),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.small,
              children: [
                _heroPill(
                  context,
                  l10n.homeComparedPreviousTemplate(
                    dash.previousMonthChange.value,
                  ),
                  icon: dash.previousMonthChange.value.startsWith('-')
                      ? Icons.trending_down
                      : Icons.trending_up,
                  color: AppColorPalette.of(context).secondaryFixed,
                ),
                Text(
                  l10n.homeDaysRemainingTemplate(
                    dash.billingDaysRemaining.value,
                  ),
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: isDark ? palette.onSurfaceVariant : palette.surfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }),
  );
  }

  Widget _heroMetric(
    BuildContext context,
    String label,
    String value,
    String unit, {
    Color? accent,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppTypography.textTheme.labelSmall?.copyWith(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColorPalette.of(context).onSurfaceVariant
              : AppColorPalette.of(context).surfaceVariant.withValues(alpha: 0.9),
        ),
      ),
      const SizedBox(height: AppSpacing.micro),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: AppTypography.currencyDisplayMobile.copyWith(
                color:
                    accent ??
                    (Theme.of(context).brightness == Brightness.dark
                        ? AppColorPalette.of(context).onSurface
                        : AppColorPalette.of(context).onPrimary),
              ),
            ),
            const SizedBox(width: AppSpacing.micro),
            Text(
              unit,
              style: AppTypography.textTheme.labelMedium?.copyWith(
                color:
                    accent ??
                    (Theme.of(context).brightness == Brightness.dark
                        ? AppColorPalette.of(context).onSurfaceVariant
                        : AppColorPalette.of(context).surfaceVariant),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _heroPill(BuildContext context, String text, {IconData? icon, Color? color}) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColorPalette.of(context).onSurface.withValues(alpha: 0.08)
              : AppColorPalette.of(context).surfaceContainerLowest.withValues(alpha: 0.14),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColorPalette.of(context).onSurface.withValues(alpha: 0.18)
                : AppColorPalette.of(context).onPrimary.withValues(alpha: 0.18),
          ),
          borderRadius: const BorderRadius.all(AppShapeTokens.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.small,
            vertical: AppSpacing.micro,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color:
                      color ??
                      (Theme.of(context).brightness == Brightness.dark
                          ? AppColorPalette.of(context).onSurface
                          : AppColorPalette.of(context).onPrimary),
                ),
                const SizedBox(width: AppSpacing.micro),
              ],
              Flexible(
                child: Text(
                  text,
                  maxLines: 2,
                  softWrap: true,
                  textAlign: TextAlign.center,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color:
                        color ??
                        (Theme.of(context).brightness == Brightness.dark
                            ? AppColorPalette.of(context).onSurface
                            : AppColorPalette.of(context).onPrimary),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
