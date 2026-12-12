import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/bill_tariff_tier.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class BillTariffTierCard extends StatelessWidget {
  const BillTariffTierCard({
    required this.l10n,
    required this.tier,
    super.key,
  });

  final AppLocalizations l10n;
  final BillTariffTier tier;

  bool get _isActive => tier.status == BillTariffTierStatus.active;
  bool get _isUpcoming => tier.status == BillTariffTierStatus.upcoming;

  @override
  Widget build(BuildContext context) {
    final card = _buildCard(context);
    return _isUpcoming ? Opacity(opacity: 0.7, child: card) : card;
  }

  Widget _buildCard(BuildContext context) {
    final borderColor = _isActive
        ? AppColorPalette.of(context).primary
        : AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.3);
    final backgroundColor = _isUpcoming
        ? AppColorPalette.of(context).surfaceContainerLow.withValues(alpha: 0.7)
        : AppColorPalette.of(context).surfaceContainerLowest;
    final titleColor = _isActive
        ? AppColorPalette.of(context).primary
        : _isUpcoming
        ? AppColorPalette.of(context).onSurfaceVariant
        : AppColorPalette.of(context).onSurface;
    final accentColor = _isActive
        ? AppColorPalette.of(context).primary
        : AppColorPalette.of(context).secondary;

    return AppSurfaceCard(
      key: ValueKey('bill-tariff-tier-card-${tier.tierNumber}'),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.small + AppSpacing.micro,
        _isActive ? AppSpacing.large + AppSpacing.small : AppSpacing.small + AppSpacing.micro,
        AppSpacing.small + AppSpacing.micro,
        AppSpacing.small + AppSpacing.micro,
      ),
      backgroundColor: backgroundColor,
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
      borderColor: borderColor,
      borderWidth: _isActive ? 2 : 1,
      elevation: _isActive ? 2 : 0.5,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTierHeader(context, titleColor),
              const SizedBox(height: AppSpacing.small),
              _buildAllocationAndCost(context, titleColor),
              const SizedBox(height: AppSpacing.small),
              _buildProgress(context, accentColor),
              const SizedBox(height: AppSpacing.micro + 2),
              _buildProgressFooter(context, titleColor, accentColor),
            ],
          ),
          if (_isActive)
            Positioned(
              top: -AppSpacing.large - AppSpacing.small,
              left: -AppSpacing.small - AppSpacing.micro,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.small + AppSpacing.micro,
                  vertical: AppSpacing.micro / 2,
                ),
                decoration: BoxDecoration(
                  color: AppColorPalette.of(context).primary,
                  borderRadius: BorderRadius.only(
                    bottomRight: AppShapeTokens.standard,
                  ),
                ),
                child: Text(
                  l10n.billBreakdownTierActiveBadge,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColorPalette.of(context).onPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTierHeader(BuildContext context, Color titleColor) => Wrap(
    spacing: AppSpacing.small,
    runSpacing: AppSpacing.small,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildStatusDot(context),
          const SizedBox(width: AppSpacing.small),
          Flexible(
            child: Text(
              _localizedTierName(context),
              softWrap: true,
              style: AppTypography.textTheme.headlineSmall?.copyWith(
                color: titleColor,
                fontWeight: _isActive ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.small,
          vertical: AppSpacing.micro / 2,
        ),
        decoration: BoxDecoration(
          color: _isActive
              ? AppColorPalette.of(context).secondaryContainer
              : AppColorPalette.of(context).surfaceContainer,
          borderRadius: const BorderRadius.all(AppShapeTokens.pill),
        ),
        child: Text(
          tier.tierNumber >= 7 && tier.remainingKwh == null
              ? (Localizations.localeOf(context).languageCode == 'ar'
                  ? 'أكثر من 1000 ك.و.س'
                  : '> 1,000 kWh')
              : l10n.billBreakdownTierRangeTemplate(
                  _formatQuantity(tier.rangeStartKwh),
                  _formatQuantity(tier.rangeEndKwh),
                ),
          style: AppTypography.textTheme.labelSmall?.copyWith(
            color: _isUpcoming
                ? (Theme.of(context).brightness == Brightness.dark
                      ? AppColorPalette.of(context).onSurfaceVariant
                      : AppColorPalette.of(context).outline)
                : AppColorPalette.of(context).primary,
            fontWeight: _isActive ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    ],
  );

  Widget _buildStatusDot(BuildContext context) {
    if (!_isActive) {
      return Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: _isUpcoming
              ? AppColorPalette.of(context).outlineVariant
              : AppColorPalette.of(context).secondary,
          shape: BoxShape.circle,
        ),
      );
    }

    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: AppColorPalette.of(context).primary,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: AppColorPalette.of(context).secondaryFixedDim, spreadRadius: 2),
        ],
      ),
    );
  }

  Widget _buildAllocationAndCost(BuildContext context, Color titleColor) => LayoutBuilder(
    builder: (context, constraints) {
      final allocation = Text(
        l10n.billBreakdownTierAllocationRateTemplate(
          _formatQuantity(tier.allocatedKwh),
          tier.rateEgpPerKwh.toStringAsFixed(2),
        ),
        style: AppTypography.textTheme.bodySmall?.copyWith(
          color: _isUpcoming
              ? (Theme.of(context).brightness == Brightness.dark
                    ? AppColorPalette.of(context).onSurfaceVariant
                    : AppColorPalette.of(context).outline)
              : AppColorPalette.of(context).onSurfaceVariant,
        ),
      );
      final cost = _buildCost(context);

      if (constraints.maxWidth < 300) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            allocation,
            const SizedBox(height: AppSpacing.micro),
            Align(alignment: AlignmentDirectional.centerStart, child: cost),
          ],
        );
      }

      return Row(
        children: [
          Expanded(child: allocation),
          const SizedBox(width: AppSpacing.small),
          cost,
        ],
      );
    },
  );

  Widget _buildCost(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Text(
        tier.costEgp.toStringAsFixed(2),
        style: AppTypography.textTheme.headlineSmall?.copyWith(
          color: _isUpcoming
              ? (Theme.of(context).brightness == Brightness.dark
                    ? AppColorPalette.of(context).onSurfaceVariant
                    : AppColorPalette.of(context).outline)
              : AppColorPalette.of(context).primary,
          fontWeight: _isUpcoming ? FontWeight.w500 : FontWeight.w700,
        ),
      ),
      const SizedBox(width: AppSpacing.micro),
      Text(
        l10n.homeCurrency,
        style: AppTypography.textTheme.labelSmall?.copyWith(
          color: _isUpcoming
              ? (Theme.of(context).brightness == Brightness.dark
                    ? AppColorPalette.of(context).onSurfaceVariant
                    : AppColorPalette.of(context).outline)
              : AppColorPalette.of(context).onSurfaceVariant,
        ),
      ),
    ],
  );

  Widget _buildProgress(BuildContext context, Color color) => ClipRRect(
    borderRadius: const BorderRadius.all(AppShapeTokens.pill),
    child: LinearProgressIndicator(
      key: ValueKey('bill-tariff-tier-progress-${tier.tierNumber}'),
      value: tier.progress,
      minHeight: _isActive
          ? 10
          : _isUpcoming
          ? 6
          : 8,
      backgroundColor: AppColorPalette.of(context).surfaceContainer,
      valueColor: AlwaysStoppedAnimation(
        _isUpcoming ? AppColorPalette.of(context).outline : color,
      ),
    ),
  );

  Widget _buildProgressFooter(BuildContext context, Color titleColor, Color accentColor) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final statusText = switch (tier.status) {
      BillTariffTierStatus.completed => l10n.billBreakdownTierCompletedStatus,
      BillTariffTierStatus.active => tier.remainingKwh != null
          ? l10n.billBreakdownTierRemainingTemplate(
              _formatQuantity(tier.remainingKwh!),
              tier.tierNumber + 1,
            )
          : (isArabic ? 'أعلى شريحة (بلا حد أقصى)' : 'Highest tier (unlimited)'),
      BillTariffTierStatus.upcoming => l10n.billBreakdownTierUpcomingStatus,
    };
    final amountText = _isUpcoming
        ? l10n.billBreakdownTierUsageTemplate(
            _formatQuantity(tier.allocatedKwh),
          )
        : l10n.billBreakdownTierProgressTemplate(
            _formatQuantity(tier.allocatedKwh),
            _formatQuantity(tier.capacityKwh),
          );

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.small,
      runSpacing: AppSpacing.micro,
      children: [
        Text(
          statusText,
          style: AppTypography.textTheme.labelSmall?.copyWith(
            color: _isUpcoming
                ? (Theme.of(context).brightness == Brightness.dark
                      ? AppColorPalette.of(context).onSurfaceVariant
                      : AppColorPalette.of(context).outline)
                : accentColor,
            fontWeight: tier.status == BillTariffTierStatus.completed || _isActive
                ? FontWeight.w600
                : FontWeight.w400,
          ),
        ),
        Text(
          amountText,
          style: AppTypography.textTheme.labelSmall?.copyWith(
            color: titleColor,
            fontWeight: _isActive ? FontWeight.w500 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  String _localizedTierName(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return switch (tier.tierNumber) {
      1 => l10n.billBreakdownTierOne,
      2 => l10n.billBreakdownTierTwo,
      3 => l10n.billBreakdownTierThree,
      4 => l10n.billBreakdownTierFour,
      5 => l10n.billBreakdownTierFive,
      6 => isArabic ? 'الشريحة السادسة' : 'Tier 6',
      7 => isArabic ? 'الشريحة السابعة' : 'Tier 7',
      _ => isArabic ? 'الشريحة ${tier.tierNumber}' : 'Tier ${tier.tierNumber}',
    };
  }

  String _formatQuantity(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : value.toString();
}
