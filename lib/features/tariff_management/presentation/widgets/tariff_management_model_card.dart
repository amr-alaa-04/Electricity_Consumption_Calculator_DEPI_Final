import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/tariff_management_data.dart';
import '../../domain/entities/tariff_tier.dart';
import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class TariffManagementModelCard extends StatelessWidget {
  const TariffManagementModelCard({
    required this.l10n,
    required this.data,
    super.key,
  });

  final AppLocalizations l10n;
  final TariffManagementData data;

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final locale = Localizations.localeOf(context).toString();
    final format = NumberFormat.decimalPattern(locale);
    final formattedDate = isArabic
        ? 'التعريفة الرسمية (أغسطس 2024)'
        : 'Aug 2024 Official Tariff';

    return AppSurfaceCard(
      key: const ValueKey('tariff-management-model-card'),
      borderRadius: const BorderRadius.all(AppShapeTokens.large),
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: palette.secondary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.micro),
                            Flexible(
                              child: Text(
                                isArabic
                                    ? 'التعريفة الرسمية المعتمدة (للعرض فقط)'
                                    : 'Official Regulated Tariff (Read-Only)',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.textTheme.labelSmall?.copyWith(
                                  color: palette.onSecondaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.small),
                    Text(
                      l10n.tariffManagementModelTitle,
                      style: AppTypography.headlineLargeMobile.copyWith(
                        color: palette.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.micro),
                    Text(
                      l10n.tariffManagementModelSubtitle,
                      style: AppTypography.textTheme.labelMedium?.copyWith(
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.small),
              AppIconTile(
                icon: Icons.electric_meter,
                size: 48,
                iconSize: 24,
                backgroundColor: palette.primaryContainer,
                iconColor: palette.primary,
                borderRadius: const BorderRadius.all(AppShapeTokens.medium),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          Row(
            children: [
              Expanded(
                child: _ModelFact(
                  icon: Icons.event_outlined,
                  label: l10n.tariffManagementEffectiveDateLabel,
                  value: formattedDate,
                ),
              ),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: _ModelFact(
                  icon: Icons.tune,
                  label: l10n.tariffManagementCalculationMethodLabel,
                  value: l10n.tariffManagementCalculationMethodValue,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.small + AppSpacing.micro),
          _UsageTrack(
            l10n: l10n,
            data: data,
            numberFormat: format,
          ),
        ],
      ),
    );
  }
}

class _ModelFact extends StatelessWidget {
  const _ModelFact({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).surfaceContainerLow,
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColorPalette.of(context).onSurfaceVariant),
              const SizedBox(width: AppSpacing.micro),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColorPalette.of(context).onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.micro),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.textTheme.bodyMedium?.copyWith(
              color: AppColorPalette.of(context).primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _UsageTrack extends StatelessWidget {
  const _UsageTrack({
    required this.l10n,
    required this.data,
    required this.numberFormat,
  });

  final AppLocalizations l10n;
  final TariffManagementData data;
  final NumberFormat numberFormat;

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final progressTiers = data.tiers
        .where((tier) => tier.progressSharePercent != null)
        .toList(growable: false);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceContainer,
        borderRadius: const BorderRadius.all(AppShapeTokens.medium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.micro,
              children: [
                Text(
                  l10n.tariffManagementCurrentUsage,
                  style: AppTypography.textTheme.labelMedium?.copyWith(
                    color: palette.onSurfaceVariant,
                  ),
                ),
                Text(
                  l10n.tariffManagementCurrentTierTemplate(
                    numberFormat.format(data.activeTierNumber),
                    numberFormat.format(data.currentConsumptionKwh),
                  ),
                  style: AppTypography.textTheme.labelMedium?.copyWith(
                    color: palette.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.small),
            ClipRRect(
              borderRadius: const BorderRadius.all(AppShapeTokens.pill),
              child: SizedBox(
                height: 8,
                child: Row(
                  children: [
                    for (var index = 0; index < progressTiers.length; index++)
                      Expanded(
                        flex: progressTiers[index].progressSharePercent!,
                        child: ColoredBox(
                          color: _segmentColor(context, progressTiers[index], index),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Align(
              alignment: AlignmentDirectional(
                -1.0 + 2.0 * (data.currentConsumptionKwh / 650.0).clamp(0.0, 1.0),
                0.0,
              ),
              child: Text(
                '● ${l10n.tariffManagementUsageCurrentMarker}',
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: palette.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.micro),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tariffManagementUsageZero,
                    style: AppTypography.textTheme.labelSmall?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    l10n.tariffManagementUsageHigh,
                    textAlign: TextAlign.end,
                    style: AppTypography.textTheme.labelSmall?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _segmentColor(BuildContext context, TariffTier tier, int index) {
    final palette = AppColorPalette.of(context);
    if (tier.isActive) return palette.primary;
    if (index < data.activeTierNumber - 1) {
      return palette.primary.withValues(alpha: [0.25, 0.4, 0.6][index.clamp(0, 2)]);
    }
    return palette.outlineVariant;
  }
}
