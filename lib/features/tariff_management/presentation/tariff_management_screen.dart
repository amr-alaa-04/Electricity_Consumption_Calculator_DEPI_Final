import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_navigation.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../tariff_management_providers.dart';
import '../domain/entities/tariff_management_data.dart';
import 'widgets/tariff_management_actions.dart';
import 'widgets/tariff_management_disclaimer.dart';
import 'widgets/tariff_management_header.dart';
import 'widgets/tariff_management_history_card.dart';
import 'widgets/tariff_management_model_card.dart';
import 'widgets/tariff_management_tier_section.dart';
import 'widgets/tariff_tier_editor_sheet.dart';
import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class TariffManagementScreen extends ConsumerWidget {
  const TariffManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final tariffData = ref.watch(tariffManagementDataProvider);
    final palette = AppColorPalette.of(context);

    return Scaffold(
      key: const ValueKey('tariff-management-screen'),
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) => Center(
            child: SizedBox(
              width: constraints.maxWidth > 480 ? 480 : constraints.maxWidth,
              child: Column(
                children: [
                  TariffManagementHeader(
                    l10n: l10n,
                    onBackPressed: () => AppNavigation.popOrGo(context, '/settings'),
                  ),
                  Expanded(
                    child: tariffData.when(
                      loading: () => Center(
                        child: CircularProgressIndicator(color: palette.primary),
                      ),
                      error: (error, stackTrace) => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.large),
                          child: Text(
                            l10n.settingsLoadError,
                            textAlign: TextAlign.center,
                            style: AppTypography.textTheme.bodyMedium?.copyWith(
                              color: palette.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      data: (data) => _TariffManagementContent(
                        l10n: l10n,
                        data: data,
                      ),
                    ),
                  ),
                  AppBottomNavigationBar(
                    currentIndex: 4,
                    destinations: [
                      NavigationDestination(
                        icon: const Icon(Icons.home_outlined),
                        selectedIcon: const Icon(Icons.home),
                        label: l10n.homeNavHome,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.speed),
                        label: l10n.homeNavReadings,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.analytics_outlined),
                        selectedIcon: const Icon(Icons.analytics),
                        label: l10n.homeNavAnalytics,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.kitchen_outlined),
                        selectedIcon: const Icon(Icons.kitchen),
                        label: l10n.homeNavAppliances,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.settings_outlined),
                        selectedIcon: const Icon(Icons.settings),
                        label: l10n.homeNavSettings,
                      ),
                    ],
                    onDestinationSelected: (index) {
                      switch (index) {
                        case 0:
                          context.go('/main-home');
                        case 1:
                          context.go('/reading-history');
                        case 2:
                          context.go('/analytics');
                        case 3:
                          context.go('/appliances');
                        case 4:
                          context.go('/settings');
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TariffManagementContent extends StatelessWidget {
  const _TariffManagementContent({required this.l10n, required this.data});

  final AppLocalizations l10n;
  final TariffManagementData data;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: const ValueKey('tariff-management-scroll'),
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.gutter,
      AppSpacing.medium,
      AppSpacing.gutter,
      AppSpacing.large,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TariffManagementDisclaimer(l10n: l10n),
        const SizedBox(height: AppSpacing.medium),
        TariffManagementModelCard(l10n: l10n, data: data),
        const SizedBox(height: AppSpacing.medium),
        TariffManagementTierSection(
          l10n: l10n,
          tierCount: data.totalTierCount,
          tiers: data.tiers,
        ),
        const SizedBox(height: AppSpacing.medium),
        TariffManagementActions(
          l10n: l10n,
          onEditPressed: () => _showTierEditor(context, data),
          onNewModelPressed: () => _showUnavailable(context),
        ),
        const SizedBox(height: AppSpacing.medium),
        TariffManagementHistoryCard(
          l10n: l10n,
          versions: data.previousVersions,
          onViewVersion: (_) => _showUnavailable(context),
        ),
      ],
    ),
  );

  void _showTierEditor(BuildContext context, TariffManagementData data) {
    final activeTier = data.tiers.firstWhere((tier) => tier.isActive);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorPalette.of(context).surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => TariffTierEditorSheet(l10n: l10n, tier: activeTier),
    );
  }

  void _showUnavailable(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.tariffManagementActionUnavailable)),
    );
  }
}
