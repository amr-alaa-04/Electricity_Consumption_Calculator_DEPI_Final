import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_navigation.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/entities/bill_breakdown_summary.dart';
import '../domain/entities/bill_saving_insight_data.dart';
import '../domain/entities/bill_tariff_tier.dart';
import '../domain/entities/bill_fees_breakdown_data.dart';
import 'widgets/bill_regulatory_disclaimer.dart';
import 'widgets/bill_saving_insight.dart';
import 'widgets/bill_summary_hero.dart';
import 'widgets/bill_breakdown_header.dart';
import 'widgets/bill_tariff_tier_card.dart';
import 'widgets/bill_fees_breakdown.dart';
import 'widgets/bill_breakdown_actions.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class BillBreakdownScreen extends StatelessWidget {
  const BillBreakdownScreen({
    required this.summary,
    required this.savingInsight,
    required this.tariffTiers,
    required this.fees,
    super.key,
  });

  final BillBreakdownSummary summary;
  final BillSavingInsightData savingInsight;
  final List<BillTariffTier> tariffTiers;
  final BillFeesBreakdownData fees;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      key: const ValueKey('bill-breakdown-screen'),
      backgroundColor: AppColorPalette.of(context).background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              children: [
                BillBreakdownHeader(
                  l10n: l10n,
                  onBackPressed: () => AppNavigation.popOrGo(context, '/analytics'),
                  onPdfPressed: () {},
                  onSharePressed: () {},
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.medium,
                      AppSpacing.small + AppSpacing.micro,
                      AppSpacing.medium,
                      AppSpacing.extraLarge,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BillRegulatoryDisclaimer(l10n: l10n),
                        const SizedBox(height: AppSpacing.medium),
                        BillSummaryHero(l10n: l10n, summary: summary),
                        const SizedBox(height: AppSpacing.medium),
                        BillSavingInsight(l10n: l10n, data: savingInsight),
                        const SizedBox(height: AppSpacing.large),
                        _buildTariffBreakdown(context, l10n),
                        const SizedBox(height: AppSpacing.medium),
                        BillFeesBreakdown(
                          l10n: l10n,
                          data: fees,
                          consumptionKwh: summary.usageKwh,
                        ),
                        BillBreakdownActions(
                          l10n: l10n,
                          onEditReading: () => context.push('/readings'),
                          onSaveToHistory: () {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    l10n.billBreakdownHistoryUnavailable,
                                  ),
                                ),
                              );
                          },
                        ),
                      ],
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
              } else if (index == 2) {
                context.go('/analytics');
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

  Widget _buildTariffBreakdown(BuildContext context, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.micro),
        child: Row(
          children: [
            Icon(Icons.stacked_line_chart, color: AppColorPalette.of(context).secondary),
            const SizedBox(width: AppSpacing.small - AppSpacing.micro),
            Expanded(
              child: Text(
                l10n.billBreakdownTariffSectionTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.headlineMedium?.copyWith(
                  color: AppColorPalette.of(context).primary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColorPalette.of(context).surfaceContainer,
                borderRadius: const BorderRadius.all(AppShapeTokens.pill),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.small,
                  vertical: AppSpacing.micro / 2,
                ),
                child: Text(
                  l10n.billBreakdownTariffSimulationLabel,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColorPalette.of(context).onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.small + AppSpacing.micro),
      for (var index = 0; index < tariffTiers.length; index++) ...[
        if (index > 0) const SizedBox(height: AppSpacing.small + AppSpacing.micro),
        BillTariffTierCard(
          l10n: l10n,
          tier: tariffTiers[index],
        ),
      ],
    ],
  );
}
