import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/bill_breakdown_summary.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class BillSummaryHero extends StatelessWidget {
  const BillSummaryHero({required this.l10n, required this.summary, super.key});

  final AppLocalizations l10n;
  final BillBreakdownSummary summary;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    child: AppSurfaceCard(
      key: const ValueKey('bill-summary-hero'),
      padding: EdgeInsets.zero,
      backgroundColor: AppColorPalette.of(context).primaryContainer,
      borderWidth: 0,
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
      elevation: 3,
      child: Stack(
        children: [
          const Positioned(
            left: -24,
            bottom: -24,
            child: IgnorePointer(
              child: Icon(
                Icons.bolt,
                size: 140,
                color: Color(0x1AFFFFFF),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.medium + AppSpacing.small),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTierAndPeriod(context),
                const SizedBox(height: AppSpacing.medium),
                _buildEstimatedTotal(context),
                const SizedBox(height: AppSpacing.medium),
                Divider(color: AppColorPalette.of(context).surfaceVariant.withValues(alpha: 0.2)),
                const SizedBox(height: AppSpacing.small),
                _buildMetrics(context),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildTierAndPeriod(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final materialL10n = MaterialLocalizations.of(context);
      final startDate = materialL10n.formatCompactDate(
        summary.billingPeriodStart,
      );
      final endDate = materialL10n.formatMediumDate(
        summary.billingPeriodEnd,
      );
      final billingPeriod = l10n.billBreakdownBillingPeriodTemplate(
        startDate,
        endDate,
        summary.billingPeriodDays,
      );
      final activeTier = _activeTierBadge(context);
      final period = Text(
        billingPeriod,
        textAlign: TextAlign.end,
        style: AppTypography.textTheme.bodySmall?.copyWith(
          color: AppColorPalette.of(context).onPrimaryContainer,
        ),
      );

      if (constraints.maxWidth < 340) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(alignment: AlignmentDirectional.centerStart, child: activeTier),
            const SizedBox(height: AppSpacing.small),
            period,
          ],
        );
      }

      return Row(
        children: [
          activeTier,
          const SizedBox(width: AppSpacing.small),
          Expanded(child: period),
        ],
      );
    },
  );

  Widget _activeTierBadge(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.small + AppSpacing.micro / 2,
      vertical: AppSpacing.micro,
    ),
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).secondaryContainer,
      borderRadius: BorderRadius.all(AppShapeTokens.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.electric_meter, color: AppColorPalette.of(context).primary, size: 16),
        const SizedBox(width: AppSpacing.micro),
        Text(
          l10n.billBreakdownActiveTierTemplate(summary.activeTierNumber),
          style: AppTypography.textTheme.labelMedium?.copyWith(
            color: AppColorPalette.of(context).primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  Widget _buildEstimatedTotal(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        l10n.billBreakdownEstimatedTotal,
        style: AppTypography.textTheme.bodySmall?.copyWith(
          color: AppColorPalette.of(context).surfaceContainerHigh,
        ),
      ),
      const SizedBox(height: AppSpacing.micro),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              summary.estimatedTotalEgp.toStringAsFixed(2),
              style: AppTypography.currencyDisplayMobile.copyWith(
                color: AppColorPalette.of(context).surfaceContainerLowest,
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            Text(
              l10n.homeCurrency,
              style: AppTypography.textTheme.headlineSmall?.copyWith(
                color: AppColorPalette.of(context).secondaryFixed,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildMetrics(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final consumption = _metric(
        context,
        l10n.billBreakdownConsumptionTotal,
        summary.usageKwh.toString(),
        l10n.homeEnergyUnit,
      );
      final model = _metric(
        context,
        l10n.billBreakdownCalculationModel,
        l10n.billBreakdownTariffModel,
      );

      if (constraints.maxWidth < 300) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            consumption,
            const SizedBox(height: AppSpacing.small),
            model,
          ],
        );
      }

      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: consumption),
          const SizedBox(width: AppSpacing.small),
          Expanded(child: model),
        ],
      );
    },
  );

  Widget _metric(BuildContext context, String label, String value, [String? unit]) => Container(
    constraints: const BoxConstraints(minHeight: 68),
    padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro / 2),
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).surfaceContainerLowest.withValues(alpha: 0.1),
      border: Border.all(
        color: AppColorPalette.of(context).surfaceContainerLowest.withValues(alpha: 0.1),
      ),
      borderRadius: const BorderRadius.all(AppShapeTokens.standard),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.textTheme.labelSmall?.copyWith(
            color: AppColorPalette.of(context).surfaceContainerHigh,
          ),
        ),
        const SizedBox(height: AppSpacing.micro),
        Text(
          unit == null ? value : '$value $unit',
          style: AppTypography.textTheme.headlineSmall?.copyWith(
            color: AppColorPalette.of(context).surfaceContainerLowest,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
