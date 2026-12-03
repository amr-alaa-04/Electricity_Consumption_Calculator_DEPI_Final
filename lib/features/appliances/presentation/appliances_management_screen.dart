import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../appliances_providers.dart';
import '../domain/entities/appliance_dashboard_data.dart';
import '../domain/entities/appliance.dart';
import 'widgets/appliance_card.dart';
import 'widgets/appliance_category_filters.dart';
import 'widgets/appliance_dashboard_summary_card.dart';
import 'widgets/appliance_form_bottom_sheet.dart';
import 'widgets/appliances_management_header.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class AppliancesManagementScreen extends ConsumerStatefulWidget {
  const AppliancesManagementScreen({super.key});

  @override
  ConsumerState<AppliancesManagementScreen> createState() => _AppliancesManagementScreenState();
}

class _AppliancesManagementScreenState extends ConsumerState<AppliancesManagementScreen> {
  Future<void> _openApplianceForm({Appliance? appliance}) async {
    final draft = await ApplianceFormBottomSheet.show(
      context,
      appliance: appliance,
    );
    if (!mounted || draft == null) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.appliancesDraftReadyFeedback)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dashboard = ref.watch(appliancesProvider);

    return Scaffold(
      key: const ValueKey('appliances-management-screen'),
      backgroundColor: AppColorPalette.of(context).background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              children: [
                AppliancesManagementHeader(
                  l10n: l10n,
                  onBackPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/main-home');
                    }
                  },
                  onAddPressed: _openApplianceForm,
                ),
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
                          Text(l10n.appliancesLoadError),
                          const SizedBox(height: AppSpacing.small),
                          TextButton.icon(
                            onPressed: () => ref.invalidate(appliancesProvider),
                            icon: Icon(Icons.refresh),
                            label: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                    data: (data) => _AppliancesContent(
                      l10n: l10n,
                      data: data,
                      onAddPressed: () => _openApplianceForm(),
                      onEditPressed: (appliance) => _openApplianceForm(appliance: appliance),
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
            currentIndex: 3,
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
                icon: Icon(Icons.analytics_outlined),
                selectedIcon: Icon(Icons.analytics),
                label: l10n.homeNavAnalytics,
              ),
              NavigationDestination(
                icon: Icon(Icons.kitchen_outlined),
                selectedIcon: Icon(Icons.kitchen),
                label: l10n.homeNavAppliances,
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                label: l10n.homeNavSettings,
              ),
            ],
            onDestinationSelected: (index) {
              if (index == 0) context.go('/main-home');
              if (index == 1) context.go('/reading-history');
              if (index == 2) context.go('/analytics');
              if (index == 3) context.go('/appliances');
              if (index == 4) context.go('/settings');
            },
          ),
        ),
      ),
    );
  }
}

class _AppliancesContent extends StatelessWidget {
  const _AppliancesContent({
    required this.l10n,
    required this.data,
    required this.onAddPressed,
    required this.onEditPressed,
  });

  final AppLocalizations l10n;
  final ApplianceDashboardData data;
  final VoidCallback onAddPressed;
  final ValueChanged<Appliance> onEditPressed;

  @override
  Widget build(BuildContext context) {
    if (data.appliances.isEmpty) {
      return _EmptyState(l10n: l10n);
    }

    final largestConsumer = _largestConsumerName(
      l10n,
      data.appliances,
      data.summary.largestConsumerApplianceId,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = constraints.maxWidth < 360
            ? AppSpacing.mobileGutter
            : AppSpacing.gutter;
        return SingleChildScrollView(
          key: const ValueKey('appliances-content-scroll'),
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            AppSpacing.small,
            horizontalPadding,
            AppSpacing.large,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ApplianceDashboardSummaryCard(
                l10n: l10n,
                summary: data.summary,
                largestConsumerName: largestConsumer,
                onAnalyzePressed: () {},
              ),
              const SizedBox(height: AppSpacing.medium),
              ApplianceCategoryFilters(l10n: l10n, appliances: data.appliances),
              const SizedBox(height: AppSpacing.medium),
              for (var index = 0; index < data.appliances.length; index++) ...[
                ApplianceCard(
                  l10n: l10n,
                  appliance: data.appliances[index],
                  onEditPressed: () => onEditPressed(data.appliances[index]),
                ),
                if (index != data.appliances.length - 1) const SizedBox(height: AppSpacing.small),
              ],
              const SizedBox(height: AppSpacing.medium),
              AppButton(
                key: const ValueKey('appliances-add-cta'),
                onPressed: onAddPressed,
                expand: true,
                leadingIcon: Icon(Icons.add_circle_outline),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: AppColorPalette.of(context).primary,
                  foregroundColor: AppColorPalette.of(context).onPrimary,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(AppShapeTokens.large),
                  ),
                ),
                child: Flexible(
                  child: Text(
                    l10n.appliancesAddButton,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.electrical_services_outlined, size: 40),
          const SizedBox(height: AppSpacing.small),
          Text(
            l10n.appliancesEmptyTitle,
            style: AppTypography.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.micro),
          Text(l10n.appliancesEmptyDescription, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

String _largestConsumerName(
  AppLocalizations l10n,
  List<Appliance> appliances,
  String largestConsumerId,
) {
  for (final appliance in appliances) {
    if (appliance.id == largestConsumerId) {
      return switch (appliance.id) {
        'appliance-living-room-ac' => l10n.appliancesNameLivingRoomAc,
        'appliance-refrigerator' => l10n.appliancesNameRefrigerator,
        'appliance-water-heater' => l10n.appliancesNameWaterHeater,
        'appliance-washing-machine' => l10n.appliancesNameWashingMachine,
        'appliance-lighting-smart-tvs' => l10n.appliancesNameLightingAndTv,
        _ => appliance.name,
      };
    }
  }
  return '';
}
