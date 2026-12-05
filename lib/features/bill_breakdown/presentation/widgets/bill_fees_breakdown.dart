import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/bill_fees_breakdown_data.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

/// Displays the supplied fee rows and estimated total without calculating them.
class BillFeesBreakdown extends StatelessWidget {
  const BillFeesBreakdown({
    required this.l10n,
    required this.data,
    required this.consumptionKwh,
    super.key,
  });

  final AppLocalizations l10n;
  final BillFeesBreakdownData data;
  final int consumptionKwh;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    key: const ValueKey('bill-fees-breakdown'),
    padding: const EdgeInsets.all(16),
    borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    elevation: 0.5,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.receipt_long, color: AppColorPalette.of(context).primary, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.billBreakdownFeesTitle,
                style: AppTypography.textTheme.titleLarge?.copyWith(
                  color: AppColorPalette.of(context).primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _FeeRow(
          icon: Icons.support_agent,
          label: l10n.billBreakdownCustomerServiceFeeForTier(
            data.customerServiceTierNumber,
          ),
          amount: data.customerServiceFeeEgp,
          currency: l10n.homeCurrency,
        ),
        const SizedBox(height: 12),
        _FeeRow(
          icon: Icons.cleaning_services,
          label: l10n.billBreakdownMunicipalFees,
          amount: data.municipalFeesEgp,
          currency: l10n.homeCurrency,
        ),
        const SizedBox(height: 12),
        _FeeRow(
          icon: Icons.functions,
          label: l10n.billBreakdownConsumptionSubtotalTemplate(consumptionKwh),
          amount: data.consumptionSubtotalEgp,
          currency: l10n.homeCurrency,
        ),
        const SizedBox(height: 12),
        _FeeRow(
          icon: Icons.account_balance,
          label: l10n.billBreakdownPreviousAccumulatedFees,
          amount: data.previousAccumulatedFeesEgp,
          currency: l10n.homeCurrency,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColorPalette.of(context).surfaceContainerLow,
            borderRadius: const BorderRadius.all(AppShapeTokens.standard),
            border: Border.all(
              color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              Text(
                l10n.billBreakdownFinalEstimatedTotal,
                style: AppTypography.textTheme.headlineSmall?.copyWith(
                  color: AppColorPalette.of(context).primary,
                ),
              ),
              Text.rich(
                key: const ValueKey('bill-breakdown-final-total-value'),
                TextSpan(
                  children: [
                    TextSpan(
                      text: data.estimatedBillTotalEgp.toStringAsFixed(2),
                      style: AppTypography.textTheme.headlineMedium?.copyWith(
                        color: AppColorPalette.of(context).primary,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    TextSpan(
                      text: ' ${l10n.homeCurrency}',
                      style: AppTypography.textTheme.bodyMedium?.copyWith(
                        color: AppColorPalette.of(context).onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _FeeRow extends StatelessWidget {
  const _FeeRow({
    required this.icon,
    required this.label,
    required this.amount,
    required this.currency,
  });

  final IconData icon;
  final String label;
  final double amount;
  final String currency;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final labelWidget = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColorPalette.of(context).onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: AppTypography.textTheme.bodyMedium?.copyWith(
                color: AppColorPalette.of(context).onSurface,
              ),
            ),
          ),
        ],
      );
      final amountWidget = Text(
        '${amount.toStringAsFixed(2)} $currency',
        textDirection: TextDirection.ltr,
        style: AppTypography.textTheme.labelLarge?.copyWith(
          color: AppColorPalette.of(context).onSurface,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      );

      if (constraints.maxWidth < 360) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            labelWidget,
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 28, top: 4),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: amountWidget,
              ),
            ),
          ],
        );
      }

      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: labelWidget),
          const SizedBox(width: 8),
          amountWidget,
        ],
      );
    },
  );
}
