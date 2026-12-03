import 'package:flutter/material.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../core/widgets/inputs/app_dropdown_field.dart';
import '../../../../core/widgets/inputs/app_number_field.dart';
import '../../../../core/widgets/inputs/app_text_field.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/appliance.dart';
import '../../domain/entities/appliance_category.dart';
import '../../domain/entities/appliance_form_draft.dart';
import '../models/appliance_form_prefill.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

/// Scrollable add/edit form that returns validated values without persisting.
class ApplianceFormBottomSheet extends StatefulWidget {
  const ApplianceFormBottomSheet({this.appliance, this.prefill, super.key})
    : assert(appliance == null || prefill == null);

  final Appliance? appliance;
  final ApplianceFormPrefill? prefill;

  static Future<ApplianceFormDraft?> show(
    BuildContext context, {
    Appliance? appliance,
    ApplianceFormPrefill? prefill,
  }) => showModalBottomSheet<ApplianceFormDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: ApplianceFormBottomSheet(appliance: appliance, prefill: prefill),
    ),
  );

  @override
  State<ApplianceFormBottomSheet> createState() => _ApplianceFormBottomSheetState();
}

class _ApplianceFormBottomSheetState extends State<ApplianceFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _powerController;
  late final TextEditingController _hoursController;
  late final TextEditingController _daysController;
  late ApplianceCategory? _category;

  bool get _isEditing => widget.appliance != null;

  @override
  void initState() {
    super.initState();
    final appliance = widget.appliance;
    final prefill = widget.prefill;
    _nameController = TextEditingController(
      text: appliance?.name ?? prefill?.name ?? '',
    );
    _powerController = TextEditingController(
      text: appliance != null
          ? _formatNumber(appliance.ratedPowerWatts)
          : _formatNullableNumber(prefill?.powerWatts),
    );
    _hoursController = TextEditingController(
      text: _formatNullableNumber(
        appliance?.operatingHoursPerDay ?? prefill?.operatingHoursPerDay,
      ),
    );
    _daysController = TextEditingController(
      text:
          appliance?.operatingDaysPerMonth?.toString() ??
          prefill?.operatingDaysPerMonth?.toString() ??
          '',
    );
    _category = appliance?.category ?? prefill?.category;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _powerController.dispose();
    _hoursController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return Material(
      key: const ValueKey('appliance-form-sheet'),
      color: AppColorPalette.of(context).surfaceContainerLowest,
      borderRadius: const BorderRadius.vertical(
        top: AppShapeTokens.extraLarge,
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.medium,
            AppSpacing.small,
            AppSpacing.medium,
            AppSpacing.medium,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColorPalette.of(context).outlineVariant,
                      borderRadius: const BorderRadius.all(AppShapeTokens.pill),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.medium),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            key: const ValueKey('appliance-form-title'),
                            _isEditing ? l10n.appliancesFormEditTitle : l10n.appliancesFormAddTitle,
                            style: AppTypography.textTheme.headlineSmall?.copyWith(
                              color: AppColorPalette.of(context).primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.micro),
                          Text(
                            l10n.appliancesFormDescription,
                            style: AppTypography.textTheme.labelMedium?.copyWith(
                              color: AppColorPalette.of(context).onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppIconButton(
                      key: const ValueKey('appliance-form-close'),
                      icon: Icon(Icons.close),
                      tooltip: l10n.appliancesFormCancel,
                      foregroundColor: AppColorPalette.of(context).onSurfaceVariant,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.medium),
                AppTextField(
                  key: const ValueKey('appliance-form-name'),
                  controller: _nameController,
                  labelText: l10n.appliancesNameLabel,
                  hintText: l10n.appliancesNameHint,
                  prefixIcon: Icon(Icons.electrical_services_outlined),
                  textInputAction: TextInputAction.next,
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? l10n.appliancesFormRequired : null,
                ),
                const SizedBox(height: AppSpacing.medium),
                AppDropdownField<ApplianceCategory>(
                  key: const ValueKey('appliance-form-category'),
                  value: _category,
                  labelText: l10n.appliancesCategoryLabel,
                  validator: (value) => value == null ? l10n.appliancesFormRequired : null,
                  onChanged: (value) => setState(() => _category = value),
                  items: [
                    for (final category in ApplianceCategory.values)
                      DropdownMenuItem(
                        value: category,
                        child: Text(_categoryLabel(l10n, category)),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.medium),
                AppNumberField(
                  key: const ValueKey('appliance-form-power'),
                  controller: _powerController,
                  labelText: l10n.appliancesPowerLabel,
                  hintText: l10n.appliancesPowerHint,
                  validator: _powerValidator(l10n),
                ),
                const SizedBox(height: AppSpacing.medium),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final hoursField = AppNumberField(
                      key: const ValueKey('appliance-form-hours'),
                      controller: _hoursController,
                      labelText: l10n.appliancesHoursLabel,
                      hintText: l10n.appliancesHoursHint,
                      validator: _hoursValidator(l10n),
                    );
                    final daysField = AppNumberField(
                      key: const ValueKey('appliance-form-days'),
                      controller: _daysController,
                      labelText: l10n.appliancesDaysLabel,
                      hintText: l10n.appliancesDaysHint,
                      validator: _daysValidator(l10n),
                    );

                    if (constraints.maxWidth < 420) {
                      return Column(
                        children: [
                          hoursField,
                          const SizedBox(height: AppSpacing.medium),
                          daysField,
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: hoursField),
                        const SizedBox(width: AppSpacing.small),
                        Expanded(child: daysField),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.medium),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        key: const ValueKey('appliance-form-save'),
                        onPressed: _submit,
                        leadingIcon: Icon(Icons.check),
                        expand: true,
                        child: Flexible(
                          child: Text(
                            l10n.appliancesFormSave,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.small),
                    AppButton(
                      key: const ValueKey('appliance-form-cancel'),
                      variant: AppButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.appliancesFormCancel),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  FormFieldValidator<String> _powerValidator(AppLocalizations l10n) => (value) {
    if (value == null || value.trim().isEmpty) return l10n.appliancesFormRequired;
    final parsed = AppNumberField.tryParse(value);
    if (parsed == null || parsed < 1 || parsed > 10000) {
      return l10n.appliancesPowerValidation;
    }
    return null;
  };

  FormFieldValidator<String> _hoursValidator(AppLocalizations l10n) => (value) {
    if (value == null || value.trim().isEmpty) return l10n.appliancesFormRequired;
    final parsed = AppNumberField.tryParse(value);
    if (parsed == null || parsed < 0 || parsed > 24) {
      return l10n.appliancesHoursValidation;
    }
    return null;
  };

  FormFieldValidator<String> _daysValidator(AppLocalizations l10n) => (value) {
    if (value == null || value.trim().isEmpty) return l10n.appliancesFormRequired;
    final parsed = AppNumberField.tryParse(value);
    if (parsed == null || parsed < 1 || parsed > 31 || parsed.truncateToDouble() != parsed) {
      return l10n.appliancesDaysValidation;
    }
    return null;
  };

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final appliance = widget.appliance;
    Navigator.of(context).pop(
      ApplianceFormDraft(
        id: appliance?.id,
        name: _nameController.text.trim(),
        category: _category!,
        powerWatts: AppNumberField.tryParse(_powerController.text)!,
        operatingHoursPerDay: AppNumberField.tryParse(_hoursController.text)!,
        operatingDaysPerMonth: AppNumberField.tryParse(_daysController.text)!.toInt(),
      ),
    );
  }

  String _categoryLabel(AppLocalizations l10n, ApplianceCategory category) => switch (category) {
    ApplianceCategory.cooling => l10n.appliancesCategoryCooling,
    ApplianceCategory.heating => l10n.appliancesCategoryHeating,
    ApplianceCategory.refrigeration => l10n.appliancesCategoryRefrigeration,
    ApplianceCategory.lighting => l10n.appliancesCategoryLighting,
    ApplianceCategory.entertainment => l10n.appliancesCategoryEntertainment,
    ApplianceCategory.cooking => l10n.appliancesCategoryCooking,
    ApplianceCategory.waterPumps => l10n.appliancesCategoryWaterPumps,
    ApplianceCategory.other => l10n.appliancesCategoryOther,
  };

  String _formatNumber(double value) =>
      value == value.truncateToDouble() ? value.toInt().toString() : value.toString();

  String _formatNullableNumber(double? value) => value == null ? '' : _formatNumber(value);
}
