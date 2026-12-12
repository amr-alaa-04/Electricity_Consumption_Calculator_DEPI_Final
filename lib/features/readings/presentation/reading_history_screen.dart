import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_navigation.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'controllers/reading_history_controller.dart';
import 'widgets/meter_switcher_sheet.dart';
import 'widgets/reading_history_entry_card.dart';
import 'widgets/reading_history_billing_period_sheet.dart';
import 'widgets/reading_history_customize_filter_sheet.dart';
import 'widgets/reading_history_filters.dart';
import 'widgets/reading_history_overview_card.dart';
import 'widgets/readings_header.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ReadingHistoryScreen extends StatelessWidget {
  const ReadingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ReadingHistoryController>()) {
      ReadingHistoryBinding().dependencies();
    }
    final controller = Get.find<ReadingHistoryController>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      key: const ValueKey('reading-history-screen'),
      backgroundColor: AppColorPalette.of(context).background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              children: [
                Obx(() {
                  // Ensure Obx always registers an observable even in demo mode.
                  final _ = controller.allRecords.length;
                  final overview = controller.overview;
                  return ReadingsHeader(
                    l10n: l10n,
                    title: l10n.readingHistoryTitle,
                    meterName: controller.activeMeterName,
                    meterNumber: overview.activeMeterNumber,
                    onBackPressed: () => AppNavigation.popOrGo(context, '/main-home'),
                    onHelpPressed: () {},
                    onMeterSelectorPressed: controller.supportsMeterSwitching
                        ? () async {
                            final switched = await MeterSwitcherSheet.show(context);
                            if (switched == true) {
                              await controller.refreshForActiveMeter();
                            }
                          }
                        : null,
                  );
                }),
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return _LoadingState(l10n: l10n);
                    }
                    if (controller.hasError.value) {
                      return _ErrorState(
                        l10n: l10n,
                        onRetry: controller.refreshForActiveMeter,
                      );
                    }

                    final overview = controller.overview;
                    final visibleRecords = controller.visibleRecords;
                    final billingCycles = controller.billingCycles;
                    final latestId = controller.latestRecordId;

                    return CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.medium,
                            AppSpacing.small,
                            AppSpacing.medium,
                            0,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ReadingHistoryOverviewCard(
                                  overview: overview,
                                  l10n: l10n,
                                ),
                                const SizedBox(height: AppSpacing.large),
                                ReadingHistoryFilters(
                                  l10n: l10n,
                                  totalReadingCount: overview.totalReadingCount,
                                  selectedFilter: controller.selectedFilter.value,
                                  selectedBillingCycle: controller.selectedBillingCycle.value,
                                  onAllSelected: controller.clearFilters,
                                  onMeterSelected: controller.selectMeter,
                                  onPeriodSelected: () => _showPeriodPicker(
                                    context,
                                    controller,
                                    l10n,
                                    billingCycles,
                                  ),
                                  onCustomizePressed: () => _showCustomizeSheet(
                                    context,
                                    controller,
                                    l10n,
                                    billingCycles,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.medium),
                                if (visibleRecords.isNotEmpty) ...[
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          l10n.readingHistorySeriesTitle,
                                          style: AppTypography.textTheme.labelMedium?.copyWith(
                                            color: AppColorPalette.of(context).onSurface,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        l10n.readingHistoryDescendingOrder,
                                        style: AppTypography.textTheme.labelSmall?.copyWith(
                                          color: AppColorPalette.of(context).onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.small),
                                ],
                              ],
                            ),
                          ),
                        ),
                        if (visibleRecords.isEmpty)
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
                            sliver: SliverToBoxAdapter(
                              child: Padding(
                                key: const ValueKey('reading-history-empty-state'),
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.extraLarge,
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.filter_alt_off_outlined,
                                      color: AppColorPalette.of(context).onSurfaceVariant,
                                      size: 32,
                                    ),
                                    const SizedBox(height: AppSpacing.small),
                                    Text(
                                      l10n.readingHistoryNoMatchingRecords,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.textTheme.bodyMedium?.copyWith(
                                        color: AppColorPalette.of(context).onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.small),
                                    TextButton.icon(
                                      key: const ValueKey('reading-history-empty-reset'),
                                      onPressed: controller.clearFilters,
                                      icon: const Icon(Icons.filter_alt_off_outlined),
                                      label: Text(l10n.readingHistoryClearFilters),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
                            sliver: SliverList.separated(
                              itemCount: visibleRecords.length,
                              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.small),
                              itemBuilder: (context, index) {
                                final record = visibleRecords[index];
                                return Obx(
                                  () => ReadingHistoryEntryCard(
                                    key: ValueKey('reading-history-entry-${record.id}'),
                                    record: record,
                                    l10n: l10n,
                                    isLatest: latestId != null && record.id == latestId,
                                    detailsExpanded: controller.isRecordExpanded(record.id),
                                    onToggleDetails: () =>
                                        controller.toggleRecordExpanded(record.id),
                                    onEditPressed: () => _showActionFeedback(
                                      context,
                                      l10n.readingHistoryEditUnavailable,
                                    ),
                                    onDeletePressed: () =>
                                        controller.deleteRecord(record.id),
                                  ),
                                );
                              },
                            ),
                          ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.medium,
                            AppSpacing.large,
                            AppSpacing.medium,
                            AppSpacing.large,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: Center(
                              child: AppButton(
                                key: const ValueKey('reading-history-add-reading'),
                                onPressed: () => context.push('/readings'),
                                leadingIcon: const Icon(Icons.add, size: 18),
                                child: Flexible(
                                  child: Text(
                                    l10n.readingHistoryAddPreviousMonth,
                                    textAlign: TextAlign.center,
                                    softWrap: true,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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
          child: AppBottomNavigationBar.primary(context, currentIndex: 1),
        ),
      ),
    );
  }

  void _showActionFeedback(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showPeriodPicker(
    BuildContext context,
    ReadingHistoryController controller,
    AppLocalizations l10n,
    List<String> billingCycles,
  ) async {
    final cycle = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColorPalette.of(context).surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: AppShapeTokens.large),
      ),
      builder: (context) => ReadingHistoryBillingPeriodSheet(
        l10n: l10n,
        billingCycles: billingCycles,
      ),
    );

    if (cycle == null || !context.mounted) return;
    controller.selectBillingCycle(cycle);
  }

  Future<void> _showCustomizeSheet(
    BuildContext context,
    ReadingHistoryController controller,
    AppLocalizations l10n,
    List<String> billingCycles,
  ) async {
    final filter = await showModalBottomSheet<ReadingHistoryFilterKind>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColorPalette.of(context).surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: AppShapeTokens.large),
      ),
      builder: (context) => ReadingHistoryCustomizeFilterSheet(l10n: l10n),
    );

    if (!context.mounted || filter == null) return;
    switch (filter) {
      case ReadingHistoryFilterKind.all:
        controller.clearFilters();
      case ReadingHistoryFilterKind.meter:
        controller.selectMeter();
      case ReadingHistoryFilterKind.period:
        await _showPeriodPicker(context, controller, l10n, billingCycles);
    }
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: AppSpacing.small),
        Text(l10n.readingHistoryLoading),
      ],
    ),
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.l10n, required this.onRetry});

  final AppLocalizations l10n;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: AppColorPalette.of(context).error, size: 32),
          const SizedBox(height: AppSpacing.small),
          Text(
            l10n.readingHistoryLoadError,
            textAlign: TextAlign.center,
            style: AppTypography.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.small),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.readingHistoryRetry),
          ),
        ],
      ),
    ),
  );
}
