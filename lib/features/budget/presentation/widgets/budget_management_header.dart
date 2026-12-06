import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class BudgetManagementHeader extends StatelessWidget {
  const BudgetManagementHeader({
    required this.l10n,
    required this.onBackPressed,
    super.key,
  });

  final AppLocalizations l10n;
  final VoidCallback onBackPressed;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AppIconButton(
        key: const ValueKey('budget-management-back'),
        icon: Transform.flip(
          flipX: Directionality.of(context) == TextDirection.rtl,
          child: const Icon(Icons.arrow_back),
        ),
        tooltip: l10n.commonBack,
        onPressed: onBackPressed,
      ),
      const SizedBox(width: AppSpacing.micro),
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColorPalette.of(context).primaryContainer,
          borderRadius: const BorderRadius.all(AppShapeTokens.medium),
          boxShadow: [
            BoxShadow(
              color: AppColorPalette.of(context).onSurface.withValues(alpha: 0.12),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          Icons.account_balance_wallet,
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColorPalette.of(context).onPrimaryContainer
              : AppColorPalette.of(context).onPrimary,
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
                color: AppColorPalette.of(context).onBackground,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              Localizations.localeOf(context).languageCode == 'ar'
                  ? 'مخطط الميزانية وجدول التشغيل اليومي للأجهزة'
                  : 'Budget & Daily Appliance Schedule Planner',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.textTheme.bodySmall?.copyWith(
                color: AppColorPalette.of(context).onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: AppSpacing.small),
      AppIconButton(
        icon: const Icon(Icons.info_outline, size: 20),
        tooltip: l10n.budgetInfoTooltip,
        foregroundColor: AppColorPalette.of(context).onSurfaceVariant,
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.budgetInfoUnavailable)),
        ),
      ),
    ],
  );
}
