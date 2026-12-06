import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/active_meter_controller.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import 'controllers/home_dashboard_controller.dart';
import 'widgets/home_disclaimer.dart';
import 'widgets/home_header.dart';
import 'widgets/home_profile_header.dart';
import 'widgets/home_consumption_card.dart';
import 'widgets/home_budget_card.dart';
import 'widgets/home_quick_actions.dart';
import 'widgets/home_trend_card.dart';
import 'widgets/home_appliances_card.dart';
import 'widgets/home_recent_reading_card.dart';
import '../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class MainHomeScreen extends StatelessWidget {
  const MainHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<HomeDashboardController>()) {
      Get.put<HomeDashboardController>(HomeDashboardController());
    }
    if (!Get.isRegistered<ActiveMeterController>()) {
      Get.put<ActiveMeterController>(ActiveMeterController(), permanent: true);
    }
    final meterCtrl = Get.find<ActiveMeterController>();
    final l10n = AppLocalizations.of(context)!;
    final palette = AppColorPalette.of(context);
    debugPrint(
      '[THEME_DIAG] MainHomeScreen brightness=${Theme.of(context).brightness.name} paletteBackground=${palette.background} scaffoldBackground=${palette.background}',
    );

    return Scaffold(
      key: const ValueKey('main-home-screen'),
      backgroundColor: palette.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final contentWidth = constraints.maxWidth > 440 ? 440.0 : constraints.maxWidth;

            return Center(
              child: SizedBox(
                width: contentWidth,
                child: Column(
                  children: [
                    HomeHeader(l10n: l10n, onNotificationsPressed: () {}),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.gutter,
                          AppSpacing.small + AppSpacing.micro,
                          AppSpacing.gutter,
                          AppSpacing.medium,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            HomeDisclaimer(l10n: l10n),
                            const SizedBox(height: AppSpacing.medium),
                            HomeProfileHeader(l10n: l10n),
                            const SizedBox(height: AppSpacing.medium),
                            HomeConsumptionCard(l10n: l10n),
                            const SizedBox(height: AppSpacing.medium),
                            HomeBudgetCard(
                              l10n: l10n,
                              onTap: () => context.push('/budget'),
                            ),
                            const SizedBox(height: AppSpacing.medium),
                            Obx(
                              () => HomeQuickActions(
                                l10n: l10n,
                                isDigitalPrepaid: meterCtrl.isDigitalPrepaid,
                                onRecordReadingPressed: () =>
                                    context.push('/readings?method=manual'),
                                onScanMeterPressed: () =>
                                    context.push('/readings?method=ocr'),
                                onVoiceReadingPressed: () =>
                                    context.push('/readings?method=voice'),
                                onCalculateBillPressed: () =>
                                    context.push('/bill-breakdown'),
                                onAppliancesPressed: () =>
                                    context.go('/appliances'),
                                onBudgetPressed: () => context.go('/budget'),
                                onTariffPressed: () =>
                                    context.push('/tariff-management'),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.medium),
                            HomeTrendCard(l10n: l10n),
                            const SizedBox(height: AppSpacing.medium),
                            HomeAppliancesCard(
                              l10n: l10n,
                              onTap: () => context.go('/appliances'),
                            ),
                            Obx(
                              () => meterCtrl.isDigitalPrepaid
                                  ? const SizedBox.shrink()
                                  : Padding(
                                      padding: const EdgeInsets.only(
                                        top: AppSpacing.medium,
                                      ),
                                      child: HomeRecentReadingCard(l10n: l10n),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    AppBottomNavigationBar.primary(context, currentIndex: 0),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
