import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/database/active_meter_controller.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../analytics/presentation/controllers/analytics_controller.dart';
import '../../../appliances/presentation/controllers/appliances_controller.dart';
import '../../../budget/presentation/controllers/budget_management_controller.dart';
import '../../../readings/presentation/controllers/reading_history_controller.dart';
import '../../../readings/presentation/controllers/readings_controller.dart';
import '../../../readings/presentation/widgets/meter_switcher_sheet.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class HomeProfileHeader extends StatelessWidget {
  const HomeProfileHeader({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final identity = Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColorPalette.of(context).surfaceContainer,
              border: Border.all(
                color: AppColorPalette.of(context).secondary.withValues(alpha: 0.35),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                l10n.homeAvatarInitials,
                style: AppTypography.textTheme.labelLarge?.copyWith(
                  color: AppColorPalette.of(context).primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.small),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        l10n.homeGreeting,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.textTheme.headlineSmall?.copyWith(
                          color: AppColorPalette.of(context).onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.micro),
                    Icon(Icons.verified, color: AppColorPalette.of(context).secondary, size: 16),
                  ],
                ),
                Text(
                  l10n.homeGreetingDate,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColorPalette.of(context).onSurfaceVariant
                        : AppColorPalette.of(context).outline,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
      if (!Get.isRegistered<ActiveMeterController>()) {
        Get.put<ActiveMeterController>(ActiveMeterController(), permanent: true);
      }
      final meterCtrl = Get.find<ActiveMeterController>();
      final meterBadge = Obx(() {
        final activeName = meterCtrl.activeMeterName;
        final isDigital = meterCtrl.isDigitalPrepaid;
        return InkWell(
          key: const ValueKey('home-meter-switcher'),
          borderRadius: const BorderRadius.all(AppShapeTokens.pill),
          onTap: () async {
            final switched = await MeterSwitcherSheet.show(context);
            if (switched == true) {
              await meterCtrl.refreshMeter();
              if (Get.isRegistered<ReadingsController>()) {
                unawaited(Get.find<ReadingsController>().refreshActiveMeter());
              }
              if (Get.isRegistered<ReadingHistoryController>()) {
                unawaited(
                  Get.find<ReadingHistoryController>().refreshForActiveMeter(),
                );
              }
              if (Get.isRegistered<AppliancesController>()) {
                unawaited(
                  Get.find<AppliancesController>().refreshForActiveMeter(),
                );
              }
              if (Get.isRegistered<AnalyticsController>()) {
                unawaited(Get.find<AnalyticsController>().loadDashboardData());
              }
              if (Get.isRegistered<BudgetManagementController>()) {
                unawaited(Get.find<BudgetManagementController>().loadBudget());
              }
            }
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColorPalette.of(context).surfaceContainer,
              border: Border.all(
                color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.3),
              ),
              borderRadius: const BorderRadius.all(AppShapeTokens.pill),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.small + AppSpacing.micro,
                vertical: AppSpacing.micro,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isDigital ? Icons.credit_card_outlined : Icons.speed,
                    color: AppColorPalette.of(context).secondary,
                    size: 16,
                  ),
                  const SizedBox(width: AppSpacing.micro),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: Text(
                      activeName.isNotEmpty ? activeName : l10n.homeSmartMeter,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.textTheme.labelSmall?.copyWith(
                        color: AppColorPalette.of(context).secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.expand_more,
                    size: 16,
                    color: AppColorPalette.of(context).secondary,
                  ),
                ],
              ),
            ),
          ),
        );
      });

      if (constraints.maxWidth < 380) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            identity,
            const SizedBox(height: AppSpacing.small),
            Align(alignment: AlignmentDirectional.centerEnd, child: meterBadge),
          ],
        );
      }
      return Row(
        children: [
          Expanded(child: identity),
          meterBadge,
        ],
      );
    },
  );
}
