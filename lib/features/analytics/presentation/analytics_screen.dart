import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/entities/analytics_summary.dart';
import 'controllers/analytics_controller.dart';
import 'widgets/analytics_appliance_distribution.dart';
import 'widgets/analytics_appliance_list.dart';
import 'widgets/analytics_consumption_chart.dart';
import 'widgets/analytics_header.dart';
import 'widgets/analytics_metric_card.dart';
import 'widgets/analytics_savings_teaser.dart';
import 'widgets/analytics_tariff_status_card.dart';
import 'widgets/analytics_title_period.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AnalyticsController>()) {
      AnalyticsBinding().dependencies();
    }
    final controller = Get.find<AnalyticsController>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      key: const ValueKey('analytics-screen'),
      backgroundColor: AppColorPalette.of(context).background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              children: [
                AnalyticsHeader(l10n: l10n),
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: AppSpacing.small),
                            Text(l10n.loading),
                          ],
                        ),
                      );
                    }
                    final data = controller.dashboardData.value;
                    if (controller.hasError.value || data == null) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l10n.analyticsLoadError),
                            const SizedBox(height: AppSpacing.small),
                            TextButton.icon(
                              onPressed: controller.loadDashboardData,
                              icon: const Icon(Icons.refresh),
                              label: Text(l10n.retry),
                            ),
                          ],
                        ),
                      );
                    }

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final horizontalPadding = constraints.maxWidth < 360
                            ? AppSpacing.mobileGutter
                            : AppSpacing.gutter;

                        return SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            AppSpacing.medium,
                            horizontalPadding,
                            AppSpacing.large,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AnalyticsTitlePeriod(l10n: l10n),
                              const SizedBox(height: AppSpacing.medium),
                              AnalyticsTariffStatusCard(
                                l10n: l10n,
                                summary: data.summary,
                              ),
                              const SizedBox(height: AppSpacing.medium),
                              Row(
                                children: [
                                  Expanded(
                                    child: AnalyticsMetricCard(
                                      label: l10n.analyticsDailyAverage,
                                      value: data.summary.dailyAverageKwh.toStringAsFixed(1),
                                      unit: l10n.analyticsKwhUnit,
                                      icon: Icons.bolt,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.small),
                                  Expanded(
                                    child: AnalyticsMetricCard(
                                      label: l10n.analyticsDailyCost,
                                      value: data.summary.dailyCostEgp.toStringAsFixed(1),
                                      unit: l10n.analyticsDailyCostUnit,
                                      icon: Icons.payments_outlined,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.small),
                                  Expanded(
                                    child: AnalyticsMetricCard(
                                      label: l10n.analyticsEfficiency,
                                      value: '${data.summary.efficiencyScore}',
                                      unit: _efficiencyLabel(
                                        l10n,
                                        data.summary.efficiencyRating,
                                      ),
                                      trailingValue: '/100',
                                      icon: Icons.eco_outlined,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.medium),
                              AnalyticsConsumptionChart(
                                l10n: l10n,
                                dailyPoints: data.dailyConsumption,
                              ),
                              const SizedBox(height: AppSpacing.medium),
                              AnalyticsApplianceDistribution(
                                l10n: l10n,
                                breakdown: data.applianceBreakdown,
                                details: AnalyticsApplianceList(
                                  l10n: l10n,
                                  appliances: data.applianceBreakdown.appliances,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.medium),
                              AnalyticsSavingsTeaser(
                                l10n: l10n,
                                data: data.savingsSimulatorTeaser,
                                onTrySimulatorPressed: () => context.push('/bill-breakdown'),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: AppBottomNavigationBar.primary(context, currentIndex: 0),
        ),
      ),
    );
  }

  String _efficiencyLabel(
    AppLocalizations l10n,
    AnalyticsEfficiencyRating rating,
  ) => switch (rating) {
    AnalyticsEfficiencyRating.veryGood => l10n.analyticsVeryGood,
  };
}
