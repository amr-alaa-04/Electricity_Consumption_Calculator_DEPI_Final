import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/inputs/app_input_decoration.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/tariff_tier.dart';
import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class TariffTierEditorSheet extends StatefulWidget {
  const TariffTierEditorSheet({
    required this.l10n,
    required this.tier,
    super.key,
  });

  final AppLocalizations l10n;
  final TariffTier tier;

  @override
  State<TariffTierEditorSheet> createState() => _TariffTierEditorSheetState();
}

class _TariffTierEditorSheetState extends State<TariffTierEditorSheet> {
  late final TextEditingController _priceController = TextEditingController(
    text: widget.tier.rateEgpPerKwh.toStringAsFixed(2),
  );
  late final TextEditingController _upperLimitController = TextEditingController(
    text: widget.tier.rangeEndKwh?.toString() ?? '',
  );

  @override
  void dispose() {
    _priceController.dispose();
    _upperLimitController.dispose();
    super.dispose();
  }

  void _adjustPrice(double difference) {
    final current = double.tryParse(_priceController.text) ?? widget.tier.rateEgpPerKwh;
    final next = (current + difference).clamp(0.10, double.infinity);
    _priceController.value = TextEditingValue(
      text: next.toStringAsFixed(2),
      selection: TextSelection.collapsed(offset: next.toStringAsFixed(2).length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final palette = AppColorPalette.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          key: const ValueKey('tariff-management-tier-editor'),
          padding: const EdgeInsets.all(AppSpacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.tune, color: palette.primary, size: 22),
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    child: Text(
                      l10n.tariffManagementEditTierFour,
                      style: AppTypography.textTheme.titleSmall?.copyWith(
                        color: palette.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('tariff-management-editor-close'),
                    tooltip: l10n.tariffManagementCancel,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.small),
              Text(
                l10n.tariffManagementEditorDescription,
                style: AppTypography.textTheme.bodySmall?.copyWith(
                  color: palette.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
              Text(
                l10n.tariffManagementPriceField,
                style: AppTypography.textTheme.labelMedium?.copyWith(
                  color: palette.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.micro),
              Row(
                children: [
                  IconButton.filledTonal(
                    key: const ValueKey('tariff-management-price-decrement'),
                    tooltip: l10n.tariffManagementDecreasePrice,
                    onPressed: () => _adjustPrice(-0.05),
                    icon: const Icon(Icons.remove),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    child: TextField(
                      key: const ValueKey('tariff-management-price-field'),
                      controller: _priceController,
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.next,
                      decoration: AppInputDecoration.build(context),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  IconButton.filledTonal(
                    key: const ValueKey('tariff-management-price-increment'),
                    tooltip: l10n.tariffManagementIncreasePrice,
                    onPressed: () => _adjustPrice(0.05),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.medium),
              Text(
                l10n.tariffManagementUpperLimitField,
                style: AppTypography.textTheme.labelMedium?.copyWith(
                  color: palette.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.micro),
              TextField(
                key: const ValueKey('tariff-management-upper-limit-field'),
                controller: _upperLimitController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                decoration: AppInputDecoration.build(context),
              ),
              const SizedBox(height: AppSpacing.medium),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      key: const ValueKey('tariff-management-editor-save'),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.tariffManagementSave),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  AppButton(
                    key: const ValueKey('tariff-management-editor-cancel'),
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.tariffManagementCancel),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
