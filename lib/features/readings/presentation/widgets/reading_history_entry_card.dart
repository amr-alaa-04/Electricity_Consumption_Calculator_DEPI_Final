import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/reading_record.dart';
import 'reading_history_entry_details.dart';

class ReadingHistoryEntryCard extends StatefulWidget {
  const ReadingHistoryEntryCard({
    required this.record,
    required this.l10n,
    required this.onEditPressed,
    required this.onDeletePressed,
    this.isLatest = false,
    super.key,
  });

  final ReadingRecord record;
  final AppLocalizations l10n;
  final bool isLatest;
  final VoidCallback onEditPressed;
  final VoidCallback onDeletePressed;

  @override
  State<ReadingHistoryEntryCard> createState() => _ReadingHistoryEntryCardState();
}

class _ReadingHistoryEntryCardState extends State<ReadingHistoryEntryCard> {
  bool _detailsExpanded = false;

  @override
  Widget build(BuildContext context) {
    final record = widget.record;

    return AppSurfaceCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(AppShapeTokens.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.isLatest)
              const SizedBox(height: 4, child: ColoredBox(color: AppColors.secondary)),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context, record),
                  const SizedBox(height: AppSpacing.small),
                  _buildMetrics(record),
                  const SizedBox(height: AppSpacing.small),
                  _buildCostAndTier(record),
                  const SizedBox(height: AppSpacing.small),
                  _buildActions(),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child: _detailsExpanded
                        ? Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.small),
                            child: ReadingHistoryEntryDetails(
                              record: record,
                              l10n: widget.l10n,
                              formattedPreviousReading: _formatNumber(
                                record.previousReading,
                              ),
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
  }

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
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (widget.isLatest)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.small,
                  vertical: AppSpacing.micro,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.secondaryFixed,
                  borderRadius: BorderRadius.all(AppShapeTokens.pill),
                ),
                child: Text(
                  widget.l10n.readingHistoryLatestBadge,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColors.onSecondaryFixed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.micro),
        Text(
          widget.l10n.readingHistoryCycleTemplate(record.billingCycle),
          style: AppTypography.textTheme.labelSmall?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
    final methodBadge = _MethodBadge(
      inputMethod: record.inputMethod,
      l10n: widget.l10n,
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

  Widget _buildMetrics(ReadingRecord record) {
    final l10n = widget.l10n;
    final consumptionLabel = widget.isLatest
        ? l10n.readingHistoryNetMonthlyConsumptionLabel
        : l10n.readingHistoryConsumptionDifferenceLabel;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.small),
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.all(AppShapeTokens.medium),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _MetricValue(
              label: l10n.readingHistoryCurrentReadingLabel,
              value: _formatNumber(record.currentReading),
              unit: l10n.homeEnergyUnit,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.small),
          Expanded(
            child: _MetricValue(
              label: consumptionLabel,
              value: '+${_formatNumber(record.consumptionDifference)}',
              unit: l10n.homeEnergyUnit,
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCostAndTier(ReadingRecord record) {
    final tierLabel = switch (record.tariffTier) {
      1 => widget.l10n.billBreakdownTierOne,
      2 => widget.l10n.billBreakdownTierTwo,
      3 => widget.l10n.billBreakdownTierThree,
      4 => widget.l10n.billBreakdownTierFour,
      5 => widget.l10n.billBreakdownTierFive,
      _ => widget.l10n.readingHistoryTierTemplate(record.tariffTier),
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
            const Icon(Icons.payments_outlined, color: AppColors.secondary, size: 20),
            Text(
              widget.l10n.readingHistoryEstimatedCostLabel,
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            Text(
              '${record.estimatedBillCostEgp.toStringAsFixed(2)} ${widget.l10n.homeCurrency}',
              style: AppTypography.textTheme.titleSmall?.copyWith(
                color: AppColors.onSurface,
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
          decoration: const BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: BorderRadius.all(AppShapeTokens.small),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.electric_meter,
                size: 16,
                color: record.tariffTier == 4 ? AppColors.warning : AppColors.secondary,
              ),
              const SizedBox(width: AppSpacing.micro),
              Text(
                tierLabel,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActions() => Row(
    children: [
      Expanded(
        child: TextButton.icon(
          key: const ValueKey('reading-history-details'),
          onPressed: () => setState(() => _detailsExpanded = !_detailsExpanded),
          icon: const Icon(Icons.info_outline, size: 18),
          label: Text(
            _detailsExpanded
                ? widget.l10n.readingHistoryHideDetails
                : widget.l10n.readingHistoryShowDetails,
          ),
          style: TextButton.styleFrom(
            alignment: AlignmentDirectional.centerStart,
            foregroundColor: AppColors.primary,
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
        tooltip: widget.l10n.readingHistoryEditReading,
        foregroundColor: AppColors.onSurfaceVariant,
        iconSize: 20,
        onPressed: widget.onEditPressed,
      ),
      AppIconButton(
        key: const ValueKey('reading-history-delete'),
        icon: const Icon(Icons.delete_outline),
        tooltip: widget.l10n.readingHistoryDeleteReading,
        foregroundColor: AppColors.error,
        iconSize: 20,
        onPressed: widget.onDeletePressed,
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
        AppColors.primary,
      ),
      ReadingInputMethod.manual => (
        l10n.readingHistoryMethodManual,
        Icons.edit_note,
        AppColors.onSurfaceVariant,
      ),
      ReadingInputMethod.voice => (
        l10n.readingHistoryMethodVoice,
        Icons.mic,
        AppColors.primary,
      ),
      ReadingInputMethod.simulator => (
        l10n.readingHistoryMethodSimulator,
        Icons.science_outlined,
        AppColors.primary,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.micro,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerHigh,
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
          color: AppColors.onSurfaceVariant,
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
