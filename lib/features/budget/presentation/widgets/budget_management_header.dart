import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

class BudgetManagementHeader extends StatelessWidget {
  const BudgetManagementHeader({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: const BorderRadius.all(AppShapeTokens.medium),
          boxShadow: [
            BoxShadow(
              color: AppColors.onSurface.withValues(alpha: 0.12),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(
          Icons.account_balance_wallet,
          color: AppColors.onPrimary,
          size: 22,
        ),
      ),
      const SizedBox(width: AppSpacing.small),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.budgetManagementTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.textTheme.headlineSmall?.copyWith(
                color: AppColors.onBackground,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              l10n.budgetManagementSubtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.textTheme.bodySmall?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: AppSpacing.small),
      AppIconButton(
        icon: const Icon(Icons.info_outline, size: 20),
        tooltip: l10n.budgetInfoTooltip,
        foregroundColor: AppColors.onSurfaceVariant,
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.budgetInfoUnavailable)),
        ),
      ),
    ],
  );
}
