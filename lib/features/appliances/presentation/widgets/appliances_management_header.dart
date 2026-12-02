import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

class AppliancesManagementHeader extends StatelessWidget {
  const AppliancesManagementHeader({
    required this.l10n,
    required this.onBackPressed,
    required this.onAddPressed,
    super.key,
  });

  final AppLocalizations l10n;
  final VoidCallback onBackPressed;
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.gutter,
      vertical: AppSpacing.small,
    ),
    child: Row(
      children: [
        AppIconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.appliancesBack,
          onPressed: onBackPressed,
          foregroundColor: AppColors.primary,
        ),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.appliancesScreenTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.headlineSmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                l10n.appliancesScreenSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.small),
        AppButton(
          key: const ValueKey('appliances-header-add'),
          onPressed: onAddPressed,
          leadingIcon: const Icon(Icons.add, size: 18),
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.small),
            backgroundColor: AppColors.primaryContainer,
            foregroundColor: AppColors.onPrimary,
            elevation: 1,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(AppShapeTokens.pill),
            ),
          ),
          child: Text(l10n.appliancesAddShort),
        ),
      ],
    ),
  );
}
