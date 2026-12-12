import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

class TariffManagementActions extends StatelessWidget {
  const TariffManagementActions({
    required this.l10n,
    required this.onEditPressed,
    required this.onNewModelPressed,
    super.key,
  });

  final AppLocalizations l10n;
  final VoidCallback onEditPressed;
  final VoidCallback onNewModelPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        l10n.tariffManagementActionsTitle,
        style: AppTypography.textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: AppSpacing.small),
      AppButton(
        key: const ValueKey('tariff-management-edit-button'),
        onPressed: onEditPressed,
        expand: true,
        leadingIcon: const Icon(Icons.edit_note, size: 20),
        child: Flexible(child: Text(l10n.tariffManagementEditTiers)),
      ),
      const SizedBox(height: AppSpacing.small),
      AppButton(
        key: const ValueKey('tariff-management-new-model-button'),
        variant: AppButtonVariant.secondary,
        onPressed: onNewModelPressed,
        expand: true,
        leadingIcon: const Icon(Icons.add_circle_outline, size: 20),
        child: Flexible(child: Text(l10n.tariffManagementNewModel)),
      ),
    ],
  );
}
