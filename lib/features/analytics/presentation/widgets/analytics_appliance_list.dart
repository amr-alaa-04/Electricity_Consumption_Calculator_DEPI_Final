import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/appliance_consumption.dart';
import 'analytics_appliance_style.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class AnalyticsApplianceList extends StatelessWidget {
  const AnalyticsApplianceList({
    required this.l10n,
    required this.appliances,
    super.key,
  });

  final AppLocalizations l10n;
  final List<ApplianceConsumption> appliances;

  @override
  Widget build(BuildContext context) {
    final seenTypes = <AnalyticsApplianceType, int>{};
    final rowKeys = <ValueKey<String>>[
      for (var i = 0; i < appliances.length; i++)
        () {
          final type = appliances[i].type;
          final count = seenTypes[type] ?? 0;
          seenTypes[type] = count + 1;
          return ValueKey(
            count == 0
                ? 'analytics-appliance-row-${type.name}'
                : 'analytics-appliance-row-${type.name}-$i',
          );
        }(),
    ];
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: appliances.length,
      separatorBuilder: (_, _) =>
          const SizedBox(height: AppSpacing.small + AppSpacing.micro),
      itemBuilder: (context, index) => _ApplianceRow(
        l10n: l10n,
        appliance: appliances[index],
        rowKey: rowKeys[index],
      ),
    );
  }
}

class _ApplianceRow extends StatelessWidget {
  const _ApplianceRow({
    required this.l10n,
    required this.appliance,
    required this.rowKey,
  });

  final AppLocalizations l10n;
  final ApplianceConsumption appliance;
  final Key rowKey;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 340;
      final applianceDetails = Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AnalyticsApplianceStyle.iconBackground(context, appliance.type),
              borderRadius: const BorderRadius.all(AppShapeTokens.medium),
              boxShadow: appliance.type == AnalyticsApplianceType.livingRoomAirConditioner
                  ? [
                      BoxShadow(
                        color: AppColorPalette.of(context).onSurface.withValues(alpha: 0.08),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              AnalyticsApplianceStyle.icon(appliance.type),
              size: 20,
              color: AnalyticsApplianceStyle.iconForeground(context, appliance.type),
            ),
          ),
          const SizedBox(width: AppSpacing.small + AppSpacing.micro),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AnalyticsApplianceStyle.localizedName(l10n, appliance.type),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.titleLarge?.copyWith(
                    color: AppColorPalette.of(context).primary,
                  ),
                ),
                if (appliance.specification case final specification?) ...[
                  const SizedBox(height: AppSpacing.micro / 2),
                  Text(
                    specification,
                    maxLines: compact ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.textTheme.labelSmall?.copyWith(
                      color: AppColorPalette.of(context).onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );

      final consumption = Text.rich(
        TextSpan(
          text: appliance.monthlyConsumptionKwh.toStringAsFixed(1),
          children: [
            TextSpan(
              text: ' ${l10n.analyticsKwhUnit}',
              style: AppTypography.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        maxLines: 1,
        textAlign: TextAlign.end,
        style: AppTypography.textTheme.labelLarge?.copyWith(
          color: AppColorPalette.of(context).primary,
          fontWeight: FontWeight.w700,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      );

      final cost = Text.rich(
        TextSpan(
          text: '${appliance.estimatedCostEgp.toStringAsFixed(2)} ${l10n.analyticsCurrencyUnit}',
          children: [
            TextSpan(
              text:
                  ' (${l10n.analyticsPercentTemplate(appliance.sharePercent.toStringAsFixed(0))})',
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: AppColorPalette.of(context).onSurfaceVariant,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        maxLines: compact ? 2 : 1,
        textAlign: TextAlign.end,
        style: AppTypography.textTheme.labelMedium?.copyWith(
          color: AppColorPalette.of(context).secondary,
          fontWeight: FontWeight.w600,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      );

      return AppSurfaceCard(
        key: rowKey,
        padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro),
        borderRadius: const BorderRadius.all(AppShapeTokens.medium),
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  applianceDetails,
                  const SizedBox(height: AppSpacing.small),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: consumption,
                  ),
                  Align(alignment: AlignmentDirectional.centerEnd, child: cost),
                ],
              )
            : Row(
                children: [
                  Expanded(child: applianceDetails),
                  const SizedBox(width: AppSpacing.medium),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [consumption, cost],
                  ),
                ],
              ),
      );
    },
  );
}
