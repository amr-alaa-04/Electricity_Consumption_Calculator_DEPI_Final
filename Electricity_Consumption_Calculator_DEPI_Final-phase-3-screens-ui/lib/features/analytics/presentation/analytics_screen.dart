import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../analytics_providers.dart';
import '../domain/entities/analytics_summary.dart';
import 'widgets/analytics_appliance_distribution.dart';
import 'widgets/analytics_appliance_list.dart';
import 'widgets/analytics_consumption_chart.dart';
import 'widgets/analytics_header.dart';
import 'widgets/analytics_metric_card.dart';
import 'widgets/analytics_savings_teaser.dart';
import 'widgets/analytics_tariff_status_card.dart';
import 'widgets/analytics_title_period.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final dashboard = ref.watch(analyticsDashboardDataProvider);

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
                  child: dashboard.when(
                    loading: () => Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          const SizedBox(height: AppSpacing.small),
                          Text(l10n.loading),
                        ],
                      ),
                    ),
                    error: (_, _) => Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.analyticsLoadError),
                          const SizedBox(height: AppSpacing.small),
                          TextButton.icon(
                            onPressed: () => ref.invalidate(
                              analyticsDashboardDataProvider,
                            ),
                            icon: Icon(Icons.refresh),
                            label: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                    data: (data) => LayoutBuilder(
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
                    ),
                  ),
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
          child: AppBottomNavigationBar(
            currentIndex: 2,
            destinations: [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: l10n.homeNavHome,
              ),
              NavigationDestination(
                icon: Icon(Icons.speed),
                label: l10n.homeNavReadings,
              ),
              NavigationDestination(
                icon: Icon(Icons.analytics),
                selectedIcon: Icon(Icons.analytics),
                label: l10n.homeNavAnalytics,
              ),
              NavigationDestination(
                icon: Icon(Icons.kitchen_outlined),
                label: l10n.homeNavAppliances,
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                label: l10n.homeNavSettings,
              ),
            ],
            onDestinationSelected: (index) {
              if (index == 0) {
                context.go('/main-home');
              } else if (index == 1) {
                context.go('/reading-history');
              } else if (index == 3) {
                context.go('/appliances');
              } else if (index == 4) {
                context.go('/settings');
              }
            },
          ),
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
