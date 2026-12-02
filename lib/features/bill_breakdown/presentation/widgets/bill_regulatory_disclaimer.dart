import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';

class BillRegulatoryDisclaimer extends StatelessWidget {
  const BillRegulatoryDisclaimer({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    key: const ValueKey('bill-regulatory-disclaimer'),
    padding: const EdgeInsets.all(AppSpacing.small + AppSpacing.micro),
    backgroundColor: AppColors.surfaceContainerHigh.withValues(alpha: 0.9),
    borderColor: AppColors.outlineVariant.withValues(alpha: 0.5),
    borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    elevation: 0.5,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: AppSpacing.micro / 2),
          padding: const EdgeInsets.all(AppSpacing.micro),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: const BorderRadius.all(AppShapeTokens.pill),
          ),
          child: const Icon(Icons.info_outline, color: AppColors.primary, size: 18),
        ),
        const SizedBox(width: AppSpacing.small + AppSpacing.micro),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.billBreakdownDisclaimerTitle,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.micro / 2),
              Text(
                l10n.billBreakdownDisclaimerBody,
                style: AppTypography.textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
