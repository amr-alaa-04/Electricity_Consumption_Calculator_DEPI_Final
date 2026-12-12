import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/tariff_tier.dart';
import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class TariffManagementTierCard extends StatelessWidget {
  const TariffManagementTierCard({
    required this.l10n,
    required this.tier,
    super.key,
  });

  final AppLocalizations l10n;
  final TariffTier tier;

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final locale = Localizations.localeOf(context).toString();
    final numberFormat = NumberFormat.decimalPattern(locale);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final title = _tierTitle(tier.tierNumbers, isArabic: isArabic);
    final range =
        tier.isAboveRange || tier.rangeStartKwh == null || tier.rangeEndKwh == null
        ? l10n.tariffManagementAboveRange
        : l10n.tariffManagementRangeTemplate(
            numberFormat.format(tier.rangeStartKwh!),
            numberFormat.format(tier.rangeEndKwh!),
          );

    return AppSurfaceCard(
      key: ValueKey('tariff-management-tier-${tier.id}'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small + AppSpacing.micro,
        vertical: AppSpacing.small,
      ),
      backgroundColor: tier.isActive ? palette.surfaceContainerLow : palette.surfaceContainerLowest,
      borderColor: tier.isActive
          ? palette.primary.withValues(alpha: 0.3)
          : palette.outlineVariant.withValues(alpha: 0.25),
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
      elevation: tier.isActive ? 2 : 0.5,
      child: Row(
        children: [
          if (tier.isActive)
            Container(
              width: 4,
              height: 56,
              margin: const EdgeInsetsDirectional.only(end: AppSpacing.small),
              decoration: BoxDecoration(
                color: palette.secondary,
                borderRadius: const BorderRadius.all(AppShapeTokens.pill),
              ),
            ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tier.isActive ? palette.primary : palette.surfaceContainer,
              borderRadius: const BorderRadius.all(AppShapeTokens.standard),
            ),
            alignment: Alignment.center,
            child: Text(
              tier.tierNumbers.map(numberFormat.format).join('-'),
              style: AppTypography.textTheme.titleSmall?.copyWith(
                color: tier.isActive ? palette.onPrimary : palette.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.small),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.micro,
                  runSpacing: AppSpacing.micro,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: AppTypography.textTheme.titleSmall?.copyWith(
                        color: tier.isActive ? palette.primary : palette.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (tier.isActive)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: palette.secondaryContainer,
                          borderRadius: const BorderRadius.all(AppShapeTokens.pill),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.small,
                            vertical: AppSpacing.micro / 2,
                          ),
                          child: Text(
                            l10n.tariffManagementCurrentRange,
                            style: AppTypography.textTheme.labelSmall?.copyWith(
                              color: palette.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.micro),
                Text(
                  range,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.labelMedium?.copyWith(
                    color: palette.onSurfaceVariant,
                    fontWeight: tier.isActive ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.small),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    tier.rateEgpPerKwh.toStringAsFixed(2),
                    style: AppTypography.textTheme.headlineSmall?.copyWith(
                      color: palette.primary,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.micro),
                  Text(
                    l10n.tariffManagementCurrencyUnit,
                    style: AppTypography.textTheme.labelSmall?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Text(
                l10n.tariffManagementPerKwh,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _tierTitle(List<int> numbers, {required bool isArabic}) {
    if (numbers.isEmpty) return l10n.tariffManagementTierSixAndSeven;
    if (numbers.length > 1) return l10n.tariffManagementTierSixAndSeven;
    return switch (numbers.single) {
      1 => l10n.tariffManagementTierOne,
      2 => l10n.tariffManagementTierTwo,
      3 => l10n.tariffManagementTierThree,
      4 => l10n.tariffManagementTierFour,
      5 => l10n.tariffManagementTierFive,
      6 => isArabic ? 'الشريحة السادسة' : 'Tier 6',
      7 => isArabic ? 'الشريحة السابعة' : 'Tier 7',
      _ => isArabic ? 'الشريحة ${numbers.single}' : 'Tier ${numbers.single}',
    };
  }
}
