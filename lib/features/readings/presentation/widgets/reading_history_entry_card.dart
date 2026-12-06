import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/reading_record.dart';
import 'reading_history_entry_details.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ReadingHistoryEntryCard extends StatelessWidget {
  const ReadingHistoryEntryCard({
    required this.record,
    required this.l10n,
    required this.onEditPressed,
    required this.onDeletePressed,
    this.isLatest = false,
    this.detailsExpanded = false,
    this.onToggleDetails,
    super.key,
  });

  final ReadingRecord record;
  final AppLocalizations l10n;
  final bool isLatest;
  final bool detailsExpanded;
  final VoidCallback? onToggleDetails;
  final VoidCallback onEditPressed;
  final VoidCallback onDeletePressed;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    padding: EdgeInsets.zero,
    child: ClipRRect(
      borderRadius: const BorderRadius.all(AppShapeTokens.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isLatest)
            SizedBox(
              height: 4,
              child: ColoredBox(color: AppColorPalette.of(context).secondary),
            ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context, record),
                const SizedBox(height: AppSpacing.small),
                _buildMetrics(context, record),
                const SizedBox(height: AppSpacing.small),
                _buildCostAndTier(context, record),
                const SizedBox(height: AppSpacing.small),
                _buildActions(context),
                AnimatedSize(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeInOut,
                  alignment: Alignment.topCenter,
                  child: detailsExpanded
                      ? Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.small),
                          child: ReadingHistoryEntryDetails(
                            record: record,
                            l10n: l10n,
                            formattedPreviousReading: _formatNumber(record.previousReading),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildHeader(BuildContext context, ReadingRecord record) {
    final date = MaterialLocalizations.of(context).formatMediumDate(
      record.readingDate,
    );
    final dateAndCycle = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.small,
          runSpacing: AppSpacing.micro,
          children: [
            Text(
              date,
              style: AppTypography.textTheme.titleMedium?.copyWith(
                color: AppColorPalette.of(context).primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (isLatest)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.small,
                  vertical: AppSpacing.micro,
                ),
                decoration: BoxDecoration(
                  color: AppColorPalette.of(context).secondaryFixed,
                  borderRadius: const BorderRadius.all(AppShapeTokens.pill),
                ),
                child: Text(
                  l10n.readingHistoryLatestBadge,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColorPalette.of(context).onSecondaryFixed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.micro),
        Text(
          l10n.readingHistoryCycleTemplate(record.billingCycle),
          style: AppTypography.textTheme.labelSmall?.copyWith(
            color: AppColorPalette.of(context).onSurfaceVariant,
          ),
        ),
      ],
    );
    final methodBadge = _MethodBadge(
      inputMethod: record.inputMethod,
      l10n: l10n,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 340) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              dateAndCycle,
              const SizedBox(height: AppSpacing.small),
              Align(alignment: AlignmentDirectional.centerStart, child: methodBadge),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: dateAndCycle),
            const SizedBox(width: AppSpacing.small),
            Flexible(
              child: Align(alignment: AlignmentDirectional.topEnd, child: methodBadge),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetrics(BuildContext context, ReadingRecord record) {
    final consumptionLabel = isLatest
        ? l10n.readingHistoryNetMonthlyConsumptionLabel
        : l10n.readingHistoryConsumptionDifferenceLabel;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.small),
      decoration: BoxDecoration(
        color: AppColorPalette.of(context).surfaceContainerLow,
        borderRadius: const BorderRadius.all(AppShapeTokens.medium),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _MetricValue(
              label: l10n.readingHistoryCurrentReadingLabel,
              value: _formatNumber(record.currentReading),
              unit: l10n.homeEnergyUnit,
              color: AppColorPalette.of(context).primary,
            ),
          ),
          const SizedBox(width: AppSpacing.small),
          Expanded(
            child: _MetricValue(
              label: consumptionLabel,
              value: '+${_formatNumber(record.consumptionDifference)}',
              unit: l10n.homeEnergyUnit,
              color: AppColorPalette.of(context).secondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCostAndTier(BuildContext context, ReadingRecord record) {
    final tierLabel = switch (record.tariffTier) {
      1 => l10n.billBreakdownTierOne,
      2 => l10n.billBreakdownTierTwo,
      3 => l10n.billBreakdownTierThree,
      4 => l10n.billBreakdownTierFour,
      5 => l10n.billBreakdownTierFive,
      _ => l10n.readingHistoryTierTemplate(record.tariffTier),
    };

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.small,
      runSpacing: AppSpacing.small,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.micro,
          runSpacing: AppSpacing.micro,
          children: [
            Icon(Icons.payments_outlined, color: AppColorPalette.of(context).secondary, size: 20),
            Text(
              l10n.readingHistoryEstimatedCostLabel,
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: AppColorPalette.of(context).onSurfaceVariant,
              ),
            ),
            Text(
              '${record.estimatedBillCostEgp.toStringAsFixed(2)} ${l10n.homeCurrency}',
              style: AppTypography.textTheme.titleSmall?.copyWith(
                color: AppColorPalette.of(context).onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.small,
            vertical: AppSpacing.micro,
          ),
          decoration: BoxDecoration(
            color: AppColorPalette.of(context).surfaceContainer,
            borderRadius: const BorderRadius.all(AppShapeTokens.small),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.electric_meter,
                size: 16,
                color: record.tariffTier == 4
                    ? AppColorPalette.of(context).warning
                    : AppColorPalette.of(context).secondary,
              ),
              const SizedBox(width: AppSpacing.micro),
              Text(
                tierLabel,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: AppColorPalette.of(context).onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context) => Row(
    children: [
      Expanded(
        child: TextButton.icon(
          key: const ValueKey('reading-history-details'),
          onPressed: onToggleDetails,
          icon: const Icon(Icons.info_outline, size: 18),
          label: Text(
            detailsExpanded
                ? l10n.readingHistoryHideDetails
                : l10n.readingHistoryShowDetails,
          ),
          style: TextButton.styleFrom(
            alignment: AlignmentDirectional.centerStart,
            foregroundColor: Theme.of(context).brightness == Brightness.dark
                ? AppColorPalette.of(context).buttonOutlinedForeground
                : AppColorPalette.of(context).primary,
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 44),
            textStyle: AppTypography.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      AppIconButton(
        key: const ValueKey('reading-history-edit'),
        icon: const Icon(Icons.edit_outlined),
        tooltip: l10n.readingHistoryEditReading,
        foregroundColor: AppColorPalette.of(context).onSurfaceVariant,
        iconSize: 20,
        onPressed: onEditPressed,
      ),
      AppIconButton(
        key: const ValueKey('reading-history-delete'),
        icon: const Icon(Icons.delete_outline),
        tooltip: l10n.readingHistoryDeleteReading,
        foregroundColor: AppColorPalette.of(context).error,
        iconSize: 20,
        onPressed: onDeletePressed,
      ),
    ],
  );
}

class _MethodBadge extends StatelessWidget {
  const _MethodBadge({required this.inputMethod, required this.l10n});

  final ReadingInputMethod inputMethod;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (inputMethod) {
      ReadingInputMethod.cameraOcr => (
        l10n.readingHistoryMethodOcr,
        Icons.document_scanner,
        AppColorPalette.of(context).primary,
      ),
      ReadingInputMethod.manual => (
        l10n.readingHistoryMethodManual,
        Icons.edit_note,
        AppColorPalette.of(context).onSurfaceVariant,
      ),
      ReadingInputMethod.voice => (
        l10n.readingHistoryMethodVoice,
        Icons.mic,
        AppColorPalette.of(context).primary,
      ),
      ReadingInputMethod.simulator => (
        l10n.readingHistoryMethodSimulator,
        Icons.science_outlined,
        AppColorPalette.of(context).primary,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.micro,
      ),
      decoration: BoxDecoration(
        color: AppColorPalette.of(context).surfaceContainerHigh,
        borderRadius: BorderRadius.all(AppShapeTokens.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: AppSpacing.micro),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricValue extends StatelessWidget {
  const _MetricValue({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  final String label;
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.textTheme.labelSmall?.copyWith(
          color: AppColorPalette.of(context).onSurfaceVariant,
        ),
      ),
      const SizedBox(height: AppSpacing.micro),
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.start,
        spacing: AppSpacing.micro,
        runSpacing: AppSpacing.micro,
        children: [
          Text(
            value,
            style: AppTypography.textTheme.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            unit,
            style: AppTypography.textTheme.labelSmall?.copyWith(color: color),
          ),
        ],
      ),
    ],
  );
}

String _formatNumber(double value) {
  final raw = value % 1 == 0 ? value.toInt().toString() : value.toString();
  final parts = raw.split('.');
  final digits = parts.first;
  final grouped = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) grouped.write(',');
    grouped.write(digits[index]);
  }
  if (parts.length == 1) return grouped.toString();
  return '${grouped.toString()}.${parts.last}';
}
