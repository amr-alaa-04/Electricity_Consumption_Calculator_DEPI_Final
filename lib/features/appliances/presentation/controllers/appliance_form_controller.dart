import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/widgets/inputs/app_number_field.dart';
import '../../data/appliance_presets.dart';
import '../../domain/entities/appliance.dart';
import '../../domain/entities/appliance_category.dart';
import '../../domain/entities/appliance_form_draft.dart';
import '../../services/appliance_visual_recognition_service.dart';
import '../models/appliance_form_prefill.dart';

/// Binding that lazily registers [ApplianceFormController].
class ApplianceFormBinding extends Bindings {
  ApplianceFormBinding({this.appliance, this.prefill});

  final Appliance? appliance;
  final ApplianceFormPrefill? prefill;

  @override
  void dependencies() {
    Get.lazyPut<ApplianceFormController>(
      () => ApplianceFormController(appliance: appliance, prefill: prefill),
    );
  }
}

/// Manages form controllers, selected category, and submission for [ApplianceFormBottomSheet].
class ApplianceFormController extends GetxController {
  ApplianceFormController({this.appliance, this.prefill}) {
    nameController = TextEditingController(
      text: appliance?.name ?? prefill?.name ?? '',
    );
    powerController = TextEditingController(
      text: appliance != null
          ? _formatNumber(appliance!.ratedPowerWatts)
          : _formatNullableNumber(prefill?.powerWatts),
    );
    hoursController = TextEditingController(
      text: _formatNullableNumber(
        appliance?.operatingHoursPerDay ?? prefill?.operatingHoursPerDay,
      ),
    );
    daysController = TextEditingController(
      text:
          appliance?.operatingDaysPerMonth?.toString() ??
          prefill?.operatingDaysPerMonth?.toString() ??
          '',
    );
    voltageController = TextEditingController(
      text: _formatNumber(appliance?.ratedVoltageVolts ?? 220.0),
    );
    ampsController = TextEditingController();
    notesController = TextEditingController();
    category = Rxn<ApplianceCategory>(appliance?.category ?? prefill?.category);
    quantity = RxInt(appliance?.quantity ?? 1);
    isLed = RxBool(appliance?.isLed ?? true);
  }

  final Appliance? appliance;
  final ApplianceFormPrefill? prefill;
  final ImagePicker _imagePicker = ImagePicker();
  final ApplianceVisualRecognitionService _recognitionService =
      ApplianceVisualRecognitionService();

  final formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController powerController;
  late final TextEditingController hoursController;
  late final TextEditingController daysController;
  late final TextEditingController voltageController;
  late final TextEditingController ampsController;
  late final TextEditingController notesController;
  late final Rxn<ApplianceCategory> category;

  void recalculateWattsFromAmps() {
    final volts = AppNumberField.tryParse(voltageController.text);
    final amps = AppNumberField.tryParse(ampsController.text);
    if (volts != null && volts >= 50 && amps != null && amps > 0) {
      powerController.text = _formatNumber((volts * amps).clamp(1.0, 10000.0));
    }
  }

  final isIdentifying = false.obs;
  final isTestingAi = false.obs;
  final identificationSource = Rxn<VisualRecognitionSource>();
  final identificationMessage = RxnString();
  final lastDebugReason = RxnString();
  final detectedModelName = RxnString();
  final detectedSpecSource = RxnString();
  final selectedPresetId = RxnString();
  final selectedVariantId = RxnString();
  final isInverter = false.obs;
  late final RxInt quantity;
  late final RxBool isLed;

  void incrementQuantity() {
    if (quantity.value < 100) quantity.value++;
  }

  void decrementQuantity() {
    if (quantity.value > 1) quantity.value--;
  }

  void toggleLed(bool value) {
    isLed.value = value;
    if (category.value == ApplianceCategory.lighting) {
      powerController.text = value ? '12' : '60';
    }
  }

  Future<String> testAiConnection() async {
    if (isTestingAi.value) return 'Busy';
    isTestingAi.value = true;
    try {
      return await _recognitionService.pingGemini();
    } finally {
      isTestingAi.value = false;
    }
  }

  AppliancePreset? get selectedPreset => selectedPresetId.value != null
      ? AppliancePresets.findById(selectedPresetId.value!)
      : null;

  void selectCategory(ApplianceCategory? value) {
    category.value = value;
  }

  /// Captures or picks a photo of the physical appliance and auto-populates
  /// the form using Gemini 2.5 Flash (online) or ML Kit Image Labeling (offline).
  Future<void> identifyFromSource(
    ImageSource source, {
    required bool isArabic,
  }) async {
    if (isIdentifying.value) return;
    final picked = await _imagePicker.pickImage(
      source: source,
      imageQuality: 65,
      maxWidth: 512,
      maxHeight: 512,
    );
    if (picked == null) return;

    isIdentifying.value = true;
    identificationMessage.value = null;
    lastDebugReason.value = null;
    try {
      final result = await _recognitionService.identifyFromImage(picked.path);
      lastDebugReason.value = _recognitionService.lastErrorReason;
      if (result == null || !result.isAppliance) {
        identificationSource.value = null;
        identificationMessage.value = isArabic
            ? 'تعذر التعرف على الجهاز تلقائياً — اختر من القائمة السريعة أو أدخل البيانات يدوياً'
            : 'Could not identify appliance — pick a quick preset or enter manually';
        return;
      }

      nameController.text = result.localizedName(isArabic);
      category.value = result.category;
      powerController.text = _formatNumber(result.estimatedWatts);
      if (result.voltage != null) {
        voltageController.text = _formatNumber(result.voltage!);
      }
      hoursController.text = _formatNumber(result.recommendedDailyHours);
      daysController.text = result.recommendedDaysPerMonth.toString();
      notesController.text = result.notes;
      identificationSource.value = result.source;
      detectedModelName.value = result.modelName;
      detectedSpecSource.value = result.specSource;
      selectedPresetId.value = result.matchedPresetId;
      selectedVariantId.value = null;
    } finally {
      isIdentifying.value = false;
    }
  }

  void selectPreset(AppliancePreset preset, {required bool isArabic}) {
    selectedPresetId.value = preset.id;
    isInverter.value = false;
    identificationSource.value = null;
    identificationMessage.value = null;
    if (preset.variants.isNotEmpty) {
      selectVariant(preset, preset.variants.first, isArabic: isArabic);
      return;
    }
    selectedVariantId.value = null;
    nameController.text = preset.localizedName(isArabic);
    category.value = preset.category;
    powerController.text = _formatNumber(preset.defaultPowerWatts);
    hoursController.text = _formatNumber(preset.defaultDailyHours);
    daysController.text = preset.defaultDaysPerMonth.toString();
  }

  void selectVariant(
    AppliancePreset preset,
    ApplianceVariantPreset variant, {
    required bool isArabic,
  }) {
    selectedPresetId.value = preset.id;
    selectedVariantId.value = variant.id;
    final applyInverter = preset.supportsInverterToggle && isInverter.value;
    final watts = applyInverter
        ? (variant.powerWatts * 0.70).roundToDouble()
        : variant.powerWatts;
    final inverterSuffix = applyInverter
        ? (isArabic ? ' - إنفرتر' : ' Inverter')
        : '';
    nameController.text =
        '${preset.localizedName(isArabic)} (${variant.localizedLabel(isArabic)}$inverterSuffix)';
    category.value = preset.category;
    powerController.text = _formatNumber(watts);
    hoursController.text = _formatNumber(variant.dailyHours);
    daysController.text = variant.daysPerMonth.toString();
  }

  void toggleInverter(bool enabled, {required bool isArabic}) {
    isInverter.value = enabled;
    final preset = selectedPreset;
    if (preset == null) return;
    final variant = preset.variants.firstWhereOrNull(
      (v) => v.id == selectedVariantId.value,
    ) ??
        preset.variants.firstOrNull;
    if (variant != null) {
      selectVariant(preset, variant, isArabic: isArabic);
    }
  }

  ApplianceFormDraft? buildValidatedDraft() {
    if (!formKey.currentState!.validate()) return null;
    return ApplianceFormDraft(
      id: appliance?.id,
      name: nameController.text.trim(),
      category: category.value!,
      powerWatts: AppNumberField.tryParse(powerController.text)!,
      voltage: AppNumberField.tryParse(voltageController.text) ?? 220.0,
      quantity: quantity.value,
      isLed: isLed.value,
      operatingHoursPerDay: AppNumberField.tryParse(hoursController.text)!,
      operatingDaysPerMonth: AppNumberField.tryParse(daysController.text)!.toInt(),
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    powerController.dispose();
    hoursController.dispose();
    daysController.dispose();
    voltageController.dispose();
    ampsController.dispose();
    notesController.dispose();
    super.onClose();
  }

  static String _formatNumber(double value) =>
      value == value.truncateToDouble() ? value.toInt().toString() : value.toString();

  static String _formatNullableNumber(double? value) =>
      value == null ? '' : _formatNumber(value);
}
