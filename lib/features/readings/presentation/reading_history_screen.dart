import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_navigation.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../reading_history_providers.dart';
import 'widgets/reading_history_entry_card.dart';
import 'widgets/reading_history_billing_period_sheet.dart';
import 'widgets/reading_history_customize_filter_sheet.dart';
import 'widgets/reading_history_filters.dart';
import 'widgets/reading_history_overview_card.dart';
import 'widgets/readings_header.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ReadingHistoryScreen extends ConsumerStatefulWidget {
  const ReadingHistoryScreen({super.key});

  @override
  ConsumerState<ReadingHistoryScreen> createState() => _ReadingHistoryScreenState();
}

class _ReadingHistoryScreenState extends ConsumerState<ReadingHistoryScreen> {
  ReadingHistoryFilterKind _selectedFilter = ReadingHistoryFilterKind.all;
  String? _selectedBillingCycle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final overview = ref.watch(readingHistoryOverviewProvider);
    final records = ref.watch(readingHistoryRecordsProvider);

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
                ReadingsHeader(
                  l10n: l10n,
                  title: l10n.readingHistoryTitle,
                  meterNumber: overview.activeMeterNumber,
                  onBackPressed: _handleBackPressed,
                  onHelpPressed: () {},
                ),
                Expanded(
                  child: records.when(
                    loading: () => _LoadingState(l10n: l10n),
                    error: (error, stackTrace) => _ErrorState(
                      l10n: l10n,
                      onRetry: () => ref.invalidate(readingHistoryRecordsProvider),
                    ),
                    data: (availableRecords) {
                      final billingCycles = availableRecords
                          .map((record) => record.billingCycle)
                          .toSet()
                          .toList(growable: false);
                      final visibleRecords = switch (_selectedFilter) {
                        ReadingHistoryFilterKind.all => availableRecords,
                        ReadingHistoryFilterKind.meter =>
                          availableRecords
                              .where(
                                (record) => record.meterId == overview.activeMeterNumber,
                              )
                              .toList(growable: false),
                        ReadingHistoryFilterKind.period =>
                          availableRecords
                              .where(
                                (record) => record.billingCycle == _selectedBillingCycle,
                              )
                              .toList(growable: false),
                      };

                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.medium,
                          AppSpacing.small,
                          AppSpacing.medium,
                          AppSpacing.large,
                        ),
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
                              selectedFilter: _selectedFilter,
                              selectedBillingCycle: _selectedBillingCycle,
                              onAllSelected: _clearFilters,
                              onMeterSelected: _selectMeter,
                              onPeriodSelected: () => _showPeriodPicker(
                                l10n,
                                billingCycles,
                              ),
                              onCustomizePressed: () => _showCustomizeSheet(
                                l10n,
                                billingCycles,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.medium),
                            if (visibleRecords.isEmpty)
                              Padding(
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
                                      onPressed: _clearFilters,
                                      icon: Icon(Icons.filter_alt_off_outlined),
                                      label: Text(l10n.readingHistoryClearFilters),
                                    ),
                                  ],
                                ),
                              )
                            else ...[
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
                              for (var index = 0; index < visibleRecords.length; index++) ...[
                                ReadingHistoryEntryCard(
                                  key: ValueKey(
                                    'reading-history-entry-${visibleRecords[index].id}',
                                  ),
                                  record: visibleRecords[index],
                                  l10n: l10n,
                                  isLatest:
                                      availableRecords.isNotEmpty &&
                                      visibleRecords[index].id == availableRecords.first.id,
                                  onEditPressed: () => _showActionFeedback(
                                    l10n.readingHistoryEditUnavailable,
                                  ),
                                  onDeletePressed: () => _showActionFeedback(
                                    l10n.readingHistoryDeleteUnavailable,
                                  ),
                                ),
                                if (index < visibleRecords.length - 1)
                                  const SizedBox(height: AppSpacing.small),
                              ],
                            ],
                            const SizedBox(height: AppSpacing.large),
                            Center(
                              child: AppButton(
                                key: const ValueKey('reading-history-add-reading'),
                                onPressed: () => context.push('/readings'),
                                leadingIcon: Icon(Icons.add, size: 18),
                                child: Flexible(
                                  child: Text(
                                    l10n.readingHistoryAddPreviousMonth,
                                    textAlign: TextAlign.center,
                                    softWrap: true,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
            currentIndex: 1,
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

  void _handleBackPressed() {
    AppNavigation.popOrGo(context, '/main-home');
  }

  void _clearFilters() {
    setState(() {
      _selectedFilter = ReadingHistoryFilterKind.all;
      _selectedBillingCycle = null;
    });
  }

  void _selectMeter() {
    setState(() {
      _selectedFilter = ReadingHistoryFilterKind.meter;
      _selectedBillingCycle = null;
    });
  }

  void _showActionFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showPeriodPicker(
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

    if (cycle == null || !mounted) return;
    setState(() {
      _selectedFilter = ReadingHistoryFilterKind.period;
      _selectedBillingCycle = cycle;
    });
  }

  Future<void> _showCustomizeSheet(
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

    if (!mounted || filter == null) return;
    switch (filter) {
      case ReadingHistoryFilterKind.all:
        _clearFilters();
      case ReadingHistoryFilterKind.meter:
        _selectMeter();
      case ReadingHistoryFilterKind.period:
        await _showPeriodPicker(l10n, billingCycles);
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
        CircularProgressIndicator(),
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
            icon: Icon(Icons.refresh),
            label: Text(l10n.readingHistoryRetry),
          ),
        ],
      ),
    ),
  );
}
