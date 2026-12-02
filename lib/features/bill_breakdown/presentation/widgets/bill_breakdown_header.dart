import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

class BillBreakdownHeader extends StatelessWidget {
  const BillBreakdownHeader({
    required this.l10n,
    required this.onBackPressed,
    required this.onPdfPressed,
    required this.onSharePressed,
    super.key,
  });

  final AppLocalizations l10n;
  final VoidCallback onBackPressed;
  final VoidCallback onPdfPressed;
  final VoidCallback onSharePressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surface.withValues(alpha: 0.9),
      border: Border(
        bottom: BorderSide(color: AppColors.outlineVariant.withValues(alpha: 0.3)),
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.onSurface.withValues(alpha: 0.04),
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
              AppIconButton(
                key: const ValueKey('bill-breakdown-back'),
                icon: const Icon(Icons.arrow_back),
                tooltip: l10n.billBreakdownBack,
                onPressed: onBackPressed,
              ),
              const SizedBox(width: AppSpacing.micro),
              const Icon(Icons.bolt, color: AppColors.primary, size: 22),
              const SizedBox(width: AppSpacing.micro),
              Expanded(
                child: Text(
                  l10n.billBreakdownTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.headlineSmall?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
              AppIconButton(
                key: const ValueKey('bill-breakdown-export-pdf'),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                tooltip: l10n.billBreakdownExportPdf,
                onPressed: onPdfPressed,
                iconSize: 22,
              ),
              AppIconButton(
                key: const ValueKey('bill-breakdown-share'),
                icon: const Icon(Icons.share_outlined),
                tooltip: l10n.billBreakdownShare,
                onPressed: onSharePressed,
                iconSize: 22,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
