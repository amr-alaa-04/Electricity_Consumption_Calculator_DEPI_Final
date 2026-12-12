import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../controllers/home_dashboard_controller.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class HomeBudgetCard extends StatelessWidget {
  const HomeBudgetCard({
    required this.l10n,
    required this.onTap,
    super.key,
  });

  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dash = Get.isRegistered<HomeDashboardController>()
        ? Get.find<HomeDashboardController>()
        : Get.put(HomeDashboardController());
    return Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AppSurfaceCard(
        key: const ValueKey('home-budget-card'),
        padding: const EdgeInsets.all(AppSpacing.medium),
        borderRadius: const BorderRadius.all(AppShapeTokens.extraLarge),
        elevation: 1,
        child: Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final title = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppIconTile(
                      icon: Icons.account_balance_wallet_outlined,
                      size: 36,
                      iconSize: 20,
                      backgroundColor: AppColorPalette.of(context).surfaceContainerHigh,
                      iconColor: AppColorPalette.of(context).primary,
                      borderRadius: BorderRadius.all(AppShapeTokens.medium),
                    ),
                    const SizedBox(width: AppSpacing.small),
                    Flexible(
                      child: Text(
                        l10n.homeMonthlyBudget,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.textTheme.headlineSmall?.copyWith(
                          color: AppColorPalette.of(context).primary,
                        ),
                      ),
                    ),
                  ],
                );
                final showWarning = dash.showBudgetWarning.value;
                if (!showWarning) {
                  return title;
                }
                final warning = _warningBadge(context, l10n.homeBudgetWarning);
                if (constraints.maxWidth < 360) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      title,
                      const SizedBox(height: AppSpacing.small),
                      Align(alignment: AlignmentDirectional.centerEnd, child: warning),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: title),
                    const SizedBox(width: AppSpacing.small),
                    warning,
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.medium),
            ClipRRect(
              borderRadius: const BorderRadius.all(AppShapeTokens.pill),
              child: LinearProgressIndicator(
                key: ValueKey('home-budget-progress'),
                value: dash.budgetProgress.value,
                minHeight: 10,
                backgroundColor: AppColorPalette.of(context).surfaceContainerHigh,
                valueColor: AlwaysStoppedAnimation(AppColorPalette.of(context).secondary),
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.micro,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${l10n.homeBudgetSpent}: '),
                      TextSpan(
                        text:
                            '${dash.budgetSpentEgp.value} ${l10n.homeCurrency} (${dash.budgetPercent.value})',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColorPalette.of(context).onSurfaceVariant
                        : AppColorPalette.of(context).outline,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${l10n.homeBudgetLimit}: '),
                      TextSpan(
                        text: '${dash.budgetLimitEgp.value} ${l10n.homeCurrency}',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColorPalette.of(context).onSurfaceVariant
                        : AppColorPalette.of(context).outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.small),
            Divider(color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.3)),
            const SizedBox(height: AppSpacing.small),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.micro,
              children: [
                Text(
                  l10n.homeBudgetRemaining,
                  style: AppTypography.textTheme.bodySmall?.copyWith(
                    color: AppColorPalette.of(context).onSurfaceVariant,
                  ),
                ),
                Text(
                  '${dash.budgetRemainingEgp.value} ${l10n.homeCurrency}',
                  style: AppTypography.textTheme.titleLarge?.copyWith(
                    color: AppColorPalette.of(context).secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        )),
      ),
    ),
  );
  }

  Widget _warningBadge(BuildContext context, String text) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).warning.withValues(alpha: 0.1),
      border: Border.all(color: AppColorPalette.of(context).warning.withValues(alpha: 0.45)),
      borderRadius: const BorderRadius.all(AppShapeTokens.pill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.small, vertical: AppSpacing.micro),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber_rounded, size: 16, color: AppColorPalette.of(context).warning),
          const SizedBox(width: AppSpacing.micro),
          Text(
            text,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: AppColorPalette.of(context).onSurface,
            ),
          ),
        ],
      ),
    ),
  );
}
