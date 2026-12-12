import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../core/widgets/inputs/app_dropdown_field.dart';
import '../../../../core/widgets/inputs/app_number_field.dart';
import '../../../../core/widgets/inputs/app_text_field.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/appliance_presets.dart';
import '../../domain/entities/appliance.dart';
import '../../domain/entities/appliance_category.dart';
import '../../domain/entities/appliance_form_draft.dart';
import '../../services/appliance_visual_recognition_service.dart';
import '../controllers/appliance_form_controller.dart';
import '../models/appliance_form_prefill.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

/// Scrollable add/edit form that returns validated values without persisting.
class ApplianceFormBottomSheet extends StatelessWidget {
  const ApplianceFormBottomSheet({this.appliance, this.prefill, super.key})
    : assert(appliance == null || prefill == null);

  final Appliance? appliance;
  final ApplianceFormPrefill? prefill;

  bool get _isEditing => appliance != null;

  static Future<ApplianceFormDraft?> show(
    BuildContext context, {
    Appliance? appliance,
    ApplianceFormPrefill? prefill,
  }) async {
    if (Get.isRegistered<ApplianceFormController>()) {
      await Get.delete<ApplianceFormController>();
    }
    if (!context.mounted) return null;
    ApplianceFormBinding(appliance: appliance, prefill: prefill).dependencies();
    try {
      return await showModalBottomSheet<ApplianceFormDraft>(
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
    } finally {
      if (Get.isRegistered<ApplianceFormController>()) {
        await Get.delete<ApplianceFormController>();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ApplianceFormController>()) {
      ApplianceFormBinding(appliance: appliance, prefill: prefill).dependencies();
    }
    final controller = Get.find<ApplianceFormController>();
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
            key: controller.formKey,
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
                      icon: const Icon(Icons.close),
                      tooltip: l10n.appliancesFormCancel,
                      foregroundColor: AppColorPalette.of(context).onSurfaceVariant,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.medium),
                _PhotoIdentificationCard(controller: controller),
                const SizedBox(height: AppSpacing.medium),
                _QuickPresetsSelector(controller: controller),
                const SizedBox(height: AppSpacing.medium),
                AppTextField(
                  key: const ValueKey('appliance-form-name'),
                  controller: controller.nameController,
                  labelText: l10n.appliancesNameLabel,
                  hintText: l10n.appliancesNameHint,
                  prefixIcon: const Icon(Icons.electrical_services_outlined),
                  textInputAction: TextInputAction.next,
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? l10n.appliancesFormRequired : null,
                ),
                const SizedBox(height: AppSpacing.medium),
                Obx(
                  () => AppDropdownField<ApplianceCategory>(
                    key: const ValueKey('appliance-form-category'),
                    value: controller.category.value,
                    labelText: l10n.appliancesCategoryLabel,
                    validator: (value) => value == null ? l10n.appliancesFormRequired : null,
                    onChanged: controller.selectCategory,
                    items: [
                      for (final category in ApplianceCategory.values)
                        DropdownMenuItem(
                          value: category,
                          child: Text(_categoryLabel(l10n, category)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.medium),
                Obx(() {
                  if (controller.category.value != ApplianceCategory.lighting) {
                    return const SizedBox.shrink();
                  }
                  final isArabic =
                      Localizations.localeOf(context).languageCode == 'ar';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.medium),
                    child: Wrap(
                      spacing: AppSpacing.small,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          isArabic ? 'نوع الإضاءة:' : 'Bulb Type:',
                          style: AppTypography.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        ChoiceChip(
                          key: const ValueKey('appliance-bulb-led'),
                          label: Text(isArabic ? 'LED (12 وات)' : 'LED (12W)'),
                          selected: controller.isLed.value,
                          onSelected: (_) => controller.toggleLed(true),
                        ),
                        ChoiceChip(
                          key: const ValueKey('appliance-bulb-standard'),
                          label: Text(
                            isArabic ? 'عادية (60 وات)' : 'Standard (60W)',
                          ),
                          selected: !controller.isLed.value,
                          onSelected: (_) => controller.toggleLed(false),
                        ),
                      ],
                    ),
                  );
                }),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isArabic =
                        Localizations.localeOf(context).languageCode == 'ar';
                    final powerField = AppNumberField(
                      key: const ValueKey('appliance-form-power'),
                      controller: controller.powerController,
                      labelText: l10n.appliancesPowerLabel,
                      hintText: l10n.appliancesPowerHint,
                      validator: _powerValidator(l10n),
                    );
                    final voltageField = AppNumberField(
                      key: const ValueKey('appliance-form-voltage'),
                      controller: controller.voltageController,
                      labelText: isArabic ? 'الجهد (فولت)' : 'Voltage (V)',
                      hintText: '220',
                      onChanged: (_) => controller.recalculateWattsFromAmps(),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.appliancesFormRequired;
                        }
                        final parsed = AppNumberField.tryParse(value);
                        if (parsed == null || parsed < 50 || parsed > 500) {
                          return isArabic ? '50–500 فولت' : '50–500 V';
                        }
                        return null;
                      },
                    );
                    final ampsField = AppNumberField(
                      key: const ValueKey('appliance-form-amps'),
                      controller: controller.ampsController,
                      labelText: isArabic ? 'الأمبير (اختياري)' : 'Amps (opt.)',
                      hintText: isArabic ? 'لحساب الوات' : 'Auto Watts',
                      onChanged: (_) => controller.recalculateWattsFromAmps(),
                    );
                    if (constraints.maxWidth < 420) {
                      return Column(
                        children: [
                          powerField,
                          const SizedBox(height: AppSpacing.medium),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: voltageField),
                              const SizedBox(width: AppSpacing.small),
                              Expanded(child: ampsField),
                            ],
                          ),
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: powerField),
                        const SizedBox(width: AppSpacing.small),
                        Expanded(child: voltageField),
                        const SizedBox(width: AppSpacing.small),
                        Expanded(child: ampsField),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.medium),
                Obx(() {
                  final isArabic =
                      Localizations.localeOf(context).languageCode == 'ar';
                  final palette = AppColorPalette.of(context);
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.medium,
                      vertical: AppSpacing.small,
                    ),
                    decoration: BoxDecoration(
                      color: palette.surfaceContainerLow,
                      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            isArabic ? 'العدد (الكمية)' : 'Quantity',
                            style: AppTypography.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('appliance-qty-decrement'),
                          onPressed: controller.quantity.value > 1
                              ? controller.decrementQuantity
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '${controller.quantity.value}',
                          key: const ValueKey('appliance-qty-value'),
                          style: AppTypography.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('appliance-qty-increment'),
                          onPressed: controller.quantity.value < 100
                              ? controller.incrementQuantity
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: AppSpacing.medium),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final hoursField = AppNumberField(
                      key: const ValueKey('appliance-form-hours'),
                      controller: controller.hoursController,
                      labelText: l10n.appliancesHoursLabel,
                      hintText: l10n.appliancesHoursHint,
                      validator: _hoursValidator(l10n),
                    );
                    final daysField = AppNumberField(
                      key: const ValueKey('appliance-form-days'),
                      controller: controller.daysController,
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
                AppTextField(
                  key: const ValueKey('appliance-form-notes'),
                  controller: controller.notesController,
                  labelText: Localizations.localeOf(context).languageCode == 'ar'
                      ? 'ملاحظات (اختياري)'
                      : 'Notes (Optional)',
                  hintText: Localizations.localeOf(context).languageCode == 'ar'
                      ? 'مثال: تكييف غرفة النوم أو ملاحظة التشغيل'
                      : 'e.g. Bedroom AC or usage note',
                  prefixIcon: const Icon(Icons.notes_outlined),
                ),
                const SizedBox(height: AppSpacing.medium),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        key: const ValueKey('appliance-form-save'),
                        onPressed: () => _submit(context, controller),
                        leadingIcon: const Icon(Icons.check),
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

  void _submit(BuildContext context, ApplianceFormController controller) {
    FocusScope.of(context).unfocus();
    final draft = controller.buildValidatedDraft();
    if (draft == null) return;
    Navigator.of(context).pop(draft);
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
}

class _PhotoIdentificationCard extends StatelessWidget {
  const _PhotoIdentificationCard({required this.controller});

  final ApplianceFormController controller;

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: palette.primaryContainer.withValues(alpha: 0.12),
        borderRadius: const BorderRadius.all(AppShapeTokens.large),
        border: Border.all(
          color: palette.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: palette.primary, size: 20),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: Text(
                  isArabic
                      ? 'تصوير الجهاز لمعرفة استهلاكه'
                      : 'Identify Appliance by Photo',
                  style: AppTypography.textTheme.titleSmall?.copyWith(
                    color: palette.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Obx(() {
                final source = controller.identificationSource.value;
                if (source == null) return const SizedBox.shrink();
                final isAi = source == VisualRecognitionSource.aiGemini;
                final specSource = controller.detectedSpecSource.value;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.small,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isAi ? palette.primary : palette.secondary,
                    borderRadius: const BorderRadius.all(AppShapeTokens.pill),
                  ),
                  child: Text(
                    isAi
                        ? (specSource ??
                              (isArabic ? 'تم التعرف بالذكاء الاصطناعي' : 'AI Identified'))
                        : (isArabic ? 'تطابق محلي بدون إنترنت' : 'Offline Preset Match'),
                    style: AppTypography.textTheme.labelSmall?.copyWith(
                      color: palette.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: AppSpacing.micro),
          Text(
            isArabic
                ? 'صوّر الجهاز نفسه (بدون ملصق المواصفات) وسنقدّر الاستهلاك وساعات التشغيل تلقائياً'
                : 'Snap the appliance itself (no spec sticker needed) to estimate wattage & daily hours',
            style: AppTypography.textTheme.bodySmall?.copyWith(
              color: palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          Obx(() {
            final busy = controller.isIdentifying.value;
            return Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('appliance-identify-camera'),
                    onPressed: busy
                        ? null
                        : () => controller.identifyFromSource(
                              ImageSource.camera,
                              isArabic: isArabic,
                            ),
                    icon: busy
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.photo_camera_outlined, size: 18),
                    label: Text(isArabic ? 'الكاميرا' : 'Camera'),
                  ),
                ),
                const SizedBox(width: AppSpacing.small),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('appliance-identify-gallery'),
                    onPressed: busy
                        ? null
                        : () => controller.identifyFromSource(
                              ImageSource.gallery,
                              isArabic: isArabic,
                            ),
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: Text(isArabic ? 'المعرض' : 'Gallery'),
                  ),
                ),
              ],
            );
          }),
          Obx(() {
            final msg = controller.identificationMessage.value;
            final modelName = controller.detectedModelName.value;
            if (msg == null && modelName == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: AppSpacing.small),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (modelName != null)
                    Text(
                      isArabic ? 'الموديل: $modelName' : 'Model: $modelName',
                      style: AppTypography.textTheme.labelMedium?.copyWith(
                        color: palette.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (msg != null)
                    Text(
                      msg,
                      style: AppTypography.textTheme.bodySmall?.copyWith(
                        color: palette.error,
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _QuickPresetsSelector extends StatelessWidget {
  const _QuickPresetsSelector({required this.controller});

  final ApplianceFormController controller;

  @override
  Widget build(BuildContext context) {
    final palette = AppColorPalette.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isArabic ? 'اختيار سريع للأجهزة الشائعة' : 'Quick Appliance Presets',
          style: AppTypography.textTheme.labelLarge?.copyWith(
            color: palette.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: AppliancePresets.all.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.small),
            itemBuilder: (context, index) {
              final preset = AppliancePresets.all[index];
              return Obx(() {
                final selected = controller.selectedPresetId.value == preset.id;
                return ChoiceChip(
                  avatar: Icon(
                    preset.icon,
                    size: 16,
                    color: selected ? palette.onPrimary : palette.primary,
                  ),
                  label: Text(preset.localizedName(isArabic)),
                  selected: selected,
                  onSelected: (_) =>
                      controller.selectPreset(preset, isArabic: isArabic),
                );
              });
            },
          ),
        ),
        Obx(() {
          final preset = controller.selectedPreset;
          if (preset == null ||
              (preset.variants.isEmpty && !preset.supportsInverterToggle)) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(top: AppSpacing.small),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (preset.variants.isNotEmpty)
                  Wrap(
                    spacing: AppSpacing.small,
                    runSpacing: AppSpacing.micro,
                    children: [
                      for (final variant in preset.variants)
                        ChoiceChip(
                          label: Text(variant.localizedLabel(isArabic)),
                          selected:
                              controller.selectedVariantId.value == variant.id,
                          onSelected: (_) => controller.selectVariant(
                            preset,
                            variant,
                            isArabic: isArabic,
                          ),
                        ),
                    ],
                  ),
                if (preset.supportsInverterToggle)
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      isArabic
                          ? 'تكييف إنفرتر (-30% استهلاك)'
                          : 'Inverter (-30% W)',
                      style: AppTypography.textTheme.bodyMedium,
                    ),
                    value: controller.isInverter.value,
                    onChanged: (value) =>
                        controller.toggleInverter(value, isArabic: isArabic),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
