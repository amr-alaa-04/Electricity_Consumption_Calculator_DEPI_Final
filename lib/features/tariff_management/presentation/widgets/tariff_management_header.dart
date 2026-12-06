import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../core/widgets/surfaces/app_icon_tile.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class TariffManagementHeader extends StatelessWidget {
  const TariffManagementHeader({
    required this.l10n,
    required this.onBackPressed,
    this.activeMeterName = '',
    this.isDigitalPrepaid = false,
    super.key,
  });

  final AppLocalizations l10n;
  final VoidCallback onBackPressed;
  final String activeMeterName;
  final bool isDigitalPrepaid;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final palette = AppColorPalette.of(context);
    return Material(
      color: palette.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutter,
          vertical: AppSpacing.small,
        ),
        child: Row(
          children: [
            AppIconButton(
              key: const ValueKey('tariff-management-back'),
              icon: Transform.flip(
                flipX: Directionality.of(context) == TextDirection.rtl,
                child: const Icon(Icons.arrow_back),
              ),
              tooltip: l10n.commonBack,
              onPressed: onBackPressed,
            ),
            const SizedBox(width: AppSpacing.micro),
            AppIconTile(
              icon: Icons.bolt,
              size: 40,
              iconSize: 22,
              backgroundColor: palette.secondary.withValues(alpha: 0.2),
              iconColor: palette.primary,
              borderRadius: const BorderRadius.all(AppShapeTokens.pill),
            ),
            const SizedBox(width: AppSpacing.small),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.tariffManagementTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.textTheme.headlineSmall?.copyWith(
                      color: palette.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.tariffManagementSubtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.textTheme.labelMedium?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  if (activeMeterName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.small,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: palette.secondaryContainer.withValues(alpha: 0.6),
                        borderRadius: const BorderRadius.all(
                          AppShapeTokens.pill,
                        ),
                      ),
                      child: Text(
                        '$activeMeterName • ${isDigitalPrepaid ? (isArabic ? 'ديجيتال مسبق الدفع' : 'Digital Prepaid') : (isArabic ? 'ميكانيكي' : 'Mechanical')}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.textTheme.labelSmall?.copyWith(
                          color: palette.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
