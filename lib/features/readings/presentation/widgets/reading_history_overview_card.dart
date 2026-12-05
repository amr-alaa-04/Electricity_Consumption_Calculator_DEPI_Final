import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/reading_history_overview.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ReadingHistoryOverviewCard extends StatelessWidget {
  const ReadingHistoryOverviewCard({
    required this.overview,
    required this.l10n,
    super.key,
  });

  final ReadingHistoryOverview overview;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    key: const ValueKey('reading-history-overview'),
    padding: const EdgeInsets.all(AppSpacing.medium),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppIconTile(
                    icon: Icons.insights,
                    size: 36,
                    iconSize: 21,
                    backgroundColor: AppColorPalette.of(context).secondaryContainer,
                    iconColor: AppColorPalette.of(context).primary,
                    borderRadius: const BorderRadius.all(AppShapeTokens.pill),
                    semanticLabel: l10n.readingHistoryActivityTitle,
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.readingHistoryActivityTitle,
                          style: AppTypography.textTheme.labelSmall?.copyWith(
                            color: AppColorPalette.of(context).onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.micro),
                        Text(
                          l10n.readingHistoryTotalCountTemplate(
                            overview.totalReadingCount,
                          ),
                          style: AppTypography.textTheme.titleMedium?.copyWith(
                            color: AppColorPalette.of(context).onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (overview.isAutomaticallyUpdated) ...[
              const SizedBox(width: AppSpacing.small),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.small,
                    vertical: AppSpacing.micro,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorPalette.of(context).secondaryFixed,
                    borderRadius: BorderRadius.all(AppShapeTokens.pill),
                  ),
                  child: Text(
                    l10n.readingHistoryUpdatedAutomatically,
                    textAlign: TextAlign.center,
                    style: AppTypography.textTheme.labelSmall?.copyWith(
                      color: AppColorPalette.of(context).onSecondaryFixed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.small),
        Container(
          padding: const EdgeInsets.all(AppSpacing.small),
          decoration: BoxDecoration(
            color: AppColorPalette.of(context).surfaceContainerLow,
            borderRadius: BorderRadius.all(AppShapeTokens.medium),
          ),
          child: Row(
            children: [
              Icon(
                Icons.event_available_outlined,
                color: AppColorPalette.of(context).secondary,
                size: 22,
                semanticLabel: l10n.readingHistoryNextRecommendedReading,
              ),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.readingHistoryNextRecommendedReading,
                      style: AppTypography.textTheme.labelMedium?.copyWith(
                        color: AppColorPalette.of(context).onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.micro),
                    Text(
                      l10n.readingHistoryDaysRemainingTemplate(
                        overview.daysRemaining,
                      ),
                      style: AppTypography.textTheme.labelSmall?.copyWith(
                        color: AppColorPalette.of(context).onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.small),
              _RecommendedDatePill(
                date: overview.recommendedReadingDate,
                l10n: l10n,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _RecommendedDatePill extends StatelessWidget {
  const _RecommendedDatePill({required this.date, required this.l10n});

  final DateTime date;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 64),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.small,
      vertical: AppSpacing.small,
    ),
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).primary,
      borderRadius: BorderRadius.all(AppShapeTokens.medium),
    ),
    child: Column(
      children: [
        Text(
          '${date.day}',
          style: AppTypography.textTheme.titleMedium?.copyWith(
            color: AppColorPalette.of(context).onPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          _monthName(date.month),
          style: AppTypography.textTheme.labelSmall?.copyWith(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColorPalette.of(context).onPrimary
                : AppColorPalette.of(context).primaryFixedDim,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );

  String _monthName(int month) => switch (month) {
    1 => l10n.readingHistoryMonthJanuary,
    2 => l10n.readingHistoryMonthFebruary,
    3 => l10n.readingHistoryMonthMarch,
    4 => l10n.readingHistoryMonthApril,
    5 => l10n.readingHistoryMonthMay,
    6 => l10n.readingHistoryMonthJune,
    7 => l10n.readingHistoryMonthJuly,
    8 => l10n.readingHistoryMonthAugust,
    9 => l10n.readingHistoryMonthSeptember,
    10 => l10n.readingHistoryMonthOctober,
    11 => l10n.readingHistoryMonthNovember,
    12 => l10n.readingHistoryMonthDecember,
    _ => '',
  };
}
