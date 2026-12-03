import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

/// Screen-specific actions shown after the bill breakdown.
class BillBreakdownActions extends StatelessWidget {
  const BillBreakdownActions({
    required this.l10n,
    required this.onEditReading,
    required this.onSaveToHistory,
    super.key,
  });

  final AppLocalizations l10n;
  final VoidCallback onEditReading;
  final VoidCallback onSaveToHistory;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.small - AppSpacing.micro),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final editButton = AppButton(
          key: const ValueKey('bill-breakdown-edit-reading'),
          onPressed: onEditReading,
          variant: AppButtonVariant.outlined,
          expand: true,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
            foregroundColor: AppColorPalette.of(context).primary,
            side: BorderSide(color: AppColorPalette.of(context).secondary),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(AppShapeTokens.medium),
            ),
            textStyle: AppTypography.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          leadingIcon: Icon(Icons.edit, size: 20),
          child: Flexible(
            child: Text(
              l10n.billBreakdownEditReading,
              maxLines: 2,
              textAlign: TextAlign.center,
            ),
          ),
        );
        final saveButton = AppButton(
          key: const ValueKey('bill-breakdown-save-history'),
          onPressed: onSaveToHistory,
          variant: AppButtonVariant.primary,
          expand: true,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
            backgroundColor: AppColorPalette.of(context).primaryContainer,
            foregroundColor: AppColorPalette.of(context).onPrimary,
            elevation: 4,
            shadowColor: AppColorPalette.of(context).primary.withValues(alpha: 0.2),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(AppShapeTokens.medium),
            ),
            textStyle: AppTypography.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          leadingIcon: Icon(Icons.bookmark, size: 20),
          child: Flexible(
            child: Text(
              l10n.billBreakdownSaveToHistory,
              maxLines: 2,
              textAlign: TextAlign.center,
            ),
          ),
        );

        if (constraints.maxWidth < 400) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              editButton,
              const SizedBox(height: AppSpacing.small + AppSpacing.micro),
              saveButton,
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: editButton),
            const SizedBox(width: AppSpacing.small + AppSpacing.micro),
            Expanded(child: saveButton),
          ],
        );
      },
    ),
  );
}
