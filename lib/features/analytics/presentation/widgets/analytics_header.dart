import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class AnalyticsHeader extends StatelessWidget {
  const AnalyticsHeader({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColorPalette.of(context).surface.withValues(alpha: 0.9),
      border: Border(
        bottom: BorderSide(
          color: AppColorPalette.of(context).outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      boxShadow: [
        BoxShadow(
          color: AppColorPalette.of(context).onSurface.withValues(alpha: 0.04),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
    ),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 448),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.medium,
            vertical: AppSpacing.small,
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.analyticsBrandName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.textTheme.titleLarge?.copyWith(
                          color: AppColorPalette.of(context).primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.small),
                    Icon(
                      Icons.bolt,
                      color: AppColorPalette.of(context).primary,
                      size: 22,
                    ),
                  ],
                ),
              ),
              AppIconButton(
                key: const ValueKey('analytics-notifications'),
                icon: const Icon(Icons.notifications_none),
                tooltip: l10n.homeNotifications,
                onPressed: () {},
                foregroundColor: AppColorPalette.of(context).onSurfaceVariant,
                iconSize: 22,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
