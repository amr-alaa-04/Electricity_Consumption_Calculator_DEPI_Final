import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/active_meter_controller.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../analytics/presentation/controllers/analytics_controller.dart';
import '../../../appliances/presentation/controllers/appliances_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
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
      final locale = Localizations.localeOf(context);
      final isArabic = locale.languageCode == 'ar';
      final formattedDate = DateFormat.yMMMMEEEEd(
        locale.toLanguageTag(),
      ).format(DateTime.now());

      Widget buildIdentity({
        required String initials,
        required String greeting,
        required bool isVerified,
      }) =>
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColorPalette.of(context).surfaceContainer,
                  border: Border.all(
                    color: AppColorPalette.of(context)
                        .secondary
                        .withValues(alpha: 0.35),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    initials,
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
                            greeting,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.textTheme.headlineSmall
                                ?.copyWith(
                                  color: AppColorPalette.of(context).onSurface,
                                ),
                          ),
                        ),
                        if (isVerified) ...[
                          const SizedBox(width: AppSpacing.micro),
                          Icon(
                            Icons.verified,
                            color: AppColorPalette.of(context).secondary,
                            size: 16,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      formattedDate,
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

      final Widget identity = Get.isRegistered<AuthController>()
          ? Obx(() {
              final auth = Get.find<AuthController>();
              final user = auth.currentUser.value;
              if (auth.isAuthenticated.value && user != null) {
                final displayName = user.fullName.isNotEmpty
                    ? user.fullName
                    : (user.email.isNotEmpty
                          ? user.email.split('@').first
                          : (isArabic ? 'مستخدم' : 'User'));
                return buildIdentity(
                  initials: user.initials,
                  greeting:
                      isArabic ? 'مرحباً، $displayName' : 'Hello, $displayName',
                  isVerified: true,
                );
              }
              return buildIdentity(
                initials: 'GU',
                greeting: isArabic ? 'مرحباً، ضيف' : 'Hello, Guest',
                isVerified: false,
              );
            })
          : buildIdentity(
              initials: 'GU',
              greeting: isArabic ? 'مرحباً، ضيف' : 'Hello, Guest',
              isVerified: false,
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
