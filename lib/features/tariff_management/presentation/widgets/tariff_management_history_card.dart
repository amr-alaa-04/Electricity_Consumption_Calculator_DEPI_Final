import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/tariff_version.dart';
import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class TariffManagementHistoryCard extends StatelessWidget {
  const TariffManagementHistoryCard({
    required this.l10n,
    required this.versions,
    required this.onViewVersion,
    super.key,
  });

  final AppLocalizations l10n;
  final List<TariffVersion> versions;
  final ValueChanged<TariffVersion> onViewVersion;

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    return AppSurfaceCard(
      key: const ValueKey('tariff-management-history-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.history, size: 20, color: palette.primary),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: Text(
                  l10n.tariffManagementHistoryTitle,
                  style: AppTypography.textTheme.titleSmall?.copyWith(
                    color: palette.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  l10n.tariffManagementHistorySubtitle,
                  textAlign: TextAlign.end,
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            l10n.tariffManagementHistoryBody,
            style: AppTypography.textTheme.bodySmall?.copyWith(
              color: palette.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          for (var index = 0; index < versions.length; index++) ...[
            if (index > 0) const SizedBox(height: AppSpacing.small),
            _VersionRow(
              l10n: l10n,
              version: versions[index],
              onView: () => onViewVersion(versions[index]),
            ),
          ],
        ],
      ),
    );
  }
}

class _VersionRow extends StatelessWidget {
  const _VersionRow({
    required this.l10n,
    required this.version,
    required this.onView,
  });

  final AppLocalizations l10n;
  final TariffVersion version;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat('MMMM yyyy', locale);
    final title = switch (version.kind) {
      TariffVersionKind.reference =>
        (version.periodStart != null && version.periodEnd != null)
            ? l10n.tariffManagementReferenceVersionTemplate(
                dateFormat.format(version.periodStart!),
                dateFormat.format(version.periodEnd!),
              )
            : l10n.tariffManagementPersonalVersionTemplate(
                version.year ?? DateTime.now().year,
              ),
      TariffVersionKind.personal => l10n.tariffManagementPersonalVersionTemplate(
        version.year ?? DateTime.now().year,
      ),
    };
    final details = switch (version.kind) {
      TariffVersionKind.reference =>
        (version.minimumRateEgp != null && version.maximumRateEgp != null)
            ? l10n.tariffManagementReferenceDetailsTemplate(
                version.tierCount,
                version.minimumRateEgp!.toStringAsFixed(2),
                version.maximumRateEgp!.toStringAsFixed(2),
              )
            : l10n.tariffManagementPersonalDetailsTemplate(version.tierCount),
      TariffVersionKind.personal => l10n.tariffManagementPersonalDetailsTemplate(
        version.tierCount,
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceContainerLow,
        borderRadius: const BorderRadius.all(AppShapeTokens.medium),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: AppSpacing.small,
          end: AppSpacing.micro,
          top: AppSpacing.micro,
          bottom: AppSpacing.micro,
        ),
        child: Row(
          children: [
            AppIconTile(
              icon: Icons.inventory_2_outlined,
              size: 32,
              iconSize: 17,
              backgroundColor: palette.surfaceContainer,
              iconColor: palette.onSurfaceVariant,
              borderRadius: const BorderRadius.all(AppShapeTokens.pill),
            ),
            const SizedBox(width: AppSpacing.small),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.textTheme.bodySmall?.copyWith(
                      color: palette.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    details,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.textTheme.labelSmall?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            AppButton(
              variant: AppButtonVariant.text,
              onPressed: onView,
              child: Text(l10n.tariffManagementViewAction),
            ),
          ],
        ),
      ),
    );
  }
}
