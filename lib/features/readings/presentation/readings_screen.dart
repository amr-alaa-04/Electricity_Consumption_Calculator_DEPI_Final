import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_navigation.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'controllers/manual_reading_controller.dart';
import 'controllers/reading_confirmation_controller.dart';
import 'controllers/reading_scanner_controller.dart';
import '../../auth/presentation/widgets/budget_auth_guard.dart';
import 'controllers/readings_controller.dart';
import 'widgets/manual_reading_input.dart';
import 'widgets/meter_switcher_sheet.dart';
import 'widgets/reading_confirmation_card.dart';
import 'widgets/reading_input_methods.dart';
import 'widgets/reading_scanner_viewfinder.dart';
import 'widgets/reading_safety_notice.dart';
import 'widgets/reading_voice_input_invitation.dart';
import 'widgets/reading_voice_input.dart';
import 'widgets/readings_header.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ReadingsScreen extends StatefulWidget {
  const ReadingsScreen({this.initialInputMethod = ReadingInputMethod.camera, super.key});

  final ReadingInputMethod initialInputMethod;

  @override
  State<ReadingsScreen> createState() => _ReadingsScreenState();
}

class _ReadingsScreenState extends State<ReadingsScreen> {
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<ReadingsController>()) {
      Get.find<ReadingsController>().selectInputMethod(widget.initialInputMethod);
    } else {
      ReadingsBinding(initialInputMethod: widget.initialInputMethod).dependencies();
      _ownsController = true;
    }
  }

  @override
  void didUpdateWidget(covariant ReadingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialInputMethod != widget.initialInputMethod &&
        Get.isRegistered<ReadingsController>()) {
      Get.find<ReadingsController>().selectInputMethod(widget.initialInputMethod);
    }
  }

  @override
  void dispose() {
    if (_ownsController && Get.isRegistered<ReadingsController>()) {
      Get.delete<ReadingsController>(force: true);
    }
    if (Get.isRegistered<ReadingConfirmationController>()) {
      Get.delete<ReadingConfirmationController>(force: true);
    }
    if (Get.isRegistered<ManualReadingController>()) {
      Get.delete<ManualReadingController>(force: true);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ReadingsController>()) {
      ReadingsBinding(initialInputMethod: widget.initialInputMethod).dependencies();
      _ownsController = true;
    }
    final controller = Get.find<ReadingsController>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      key: const ValueKey('readings-screen'),
      backgroundColor: AppColorPalette.of(context).background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              children: [
                Obx(
                  () => ReadingsHeader(
                    l10n: l10n,
                    meterName: controller.activeMeterName.value,
                    onBackPressed: () =>
                        AppNavigation.popOrGo(context, '/reading-history'),
                    onHelpPressed: () {},
                    onMeterSelectorPressed: () async {
                      final switched = await MeterSwitcherSheet.show(context);
                      if (switched == true) {
                        await controller.refreshActiveMeter();
                      }
                    },
                  ),
                ),
                Expanded(
                  child: Obx(() {
                    if (controller.isDigitalPrepaidMeter) {
                      final palette = AppColorPalette.of(context);
                      final isArabic =
                          Localizations.localeOf(context).languageCode == 'ar';
                      return Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(AppSpacing.large),
                          child: Container(
                            key: const ValueKey('readings-digital-prepaid-banner'),
                            padding: const EdgeInsets.all(AppSpacing.large),
                            decoration: BoxDecoration(
                              color: palette.secondaryContainer.withValues(
                                alpha: 0.45,
                              ),
                              borderRadius: const BorderRadius.all(
                                AppShapeTokens.extraLarge,
                              ),
                              border: Border.all(
                                color: palette.secondary.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Center(
                                  child: Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: palette.secondary.withValues(
                                        alpha: 0.14,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.credit_card_outlined,
                                      color: palette.secondary,
                                      size: 28,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.medium),
                                Text(
                                  isArabic
                                      ? 'عداد ديجيتال (مسبق الدفع)'
                                      : 'Digital Prepaid Meter',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.textTheme.headlineSmall
                                      ?.copyWith(
                                        color: palette.secondary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: AppSpacing.small),
                                Text(
                                  isArabic
                                      ? 'هذا العداد يعمل بالكارت ولا يتطلب تسجيل قراءات دورية. يمكنك متابعة الأجهزة والميزانية مباشرة.'
                                      : 'Periodic cumulative meter readings are not required for prepaid meters. Jump straight to Appliances or Budget.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.textTheme.bodyMedium
                                      ?.copyWith(
                                        color: palette.onSurfaceVariant,
                                      ),
                                ),
                                const SizedBox(height: AppSpacing.large),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            context.go('/appliances'),
                                        icon: const Icon(
                                          Icons.kitchen_outlined,
                                          size: 18,
                                        ),
                                        label: Text(
                                          isArabic ? 'الأجهزة' : 'Appliances',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.small),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                    BudgetAuthGuard.navigateToBudget(context),
                                        icon: const Icon(
                                          Icons.account_balance_wallet_outlined,
                                          size: 18,
                                        ),
                                        label: Text(
                                          isArabic ? 'الميزانية' : 'Budget',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.medium,
                        AppSpacing.small,
                        AppSpacing.medium,
                        AppSpacing.large,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                        Obx(
                          () => ReadingInputMethods(
                            l10n: l10n,
                            selectedMethod: controller.selectedInputMethod.value,
                            onMethodSelected: controller.selectInputMethod,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        Obx(() {
                          final method = controller.selectedInputMethod.value;
                          if (method == ReadingInputMethod.manual) {
                            return ManualReadingInput(
                              key: const ValueKey('manual-reading-input'),
                              l10n: l10n,
                              onReadingConfirmed: controller.updateAcceptedReading,
                            );
                          }
                          if (method == ReadingInputMethod.camera) {
                            return Obx(
                              () => ReadingScannerViewfinder(
                                l10n: l10n,
                                readingDigits: controller.detectedReadingDigits.value,
                                readingFraction: controller.detectedReadingFraction.value,
                                accuracyPercent: controller.ocrAccuracyPercent.value,
                                ocrVersion: '2.4',
                                isProcessing: controller.isOcrProcessing.value,
                                onFlashPressed: () {
                                  if (Get.isRegistered<ReadingScannerController>()) {
                                    Get.find<ReadingScannerController>().toggleFlash();
                                  }
                                },
                                onRetakePressed: () => context.push('/meter-scanner'),
                                onGalleryPressed: () async {
                                  final palette = AppColorPalette.of(context);
                                  final success = await controller.pickCropAndRecognize(
                                    toolbarColor: palette.primary,
                                    toolbarWidgetColor: palette.onPrimary,
                                    activeControlsColor: palette.secondary,
                                    cropTitle: l10n.readingsMethodCamera,
                                  );
                                  if (success == false && context.mounted) {
                                    final isArabic =
                                        Localizations.localeOf(context).languageCode == 'ar';
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            isArabic
                                                ? 'الأرقام غير واضحة. يرجى اقتصاص منطقة أرقام العداد بدقة.'
                                                : 'Digits unclear. Please re-crop tightly around the 6 meter digits.',
                                          ),
                                        ),
                                      );
                                  }
                                },
                              ),
                            );
                          }
                          return ReadingVoiceInput(
                            l10n: l10n,
                            resultError: controller.voiceParsingError.value,
                            onFinalResult: (transcript) =>
                                controller.handleVoiceFinalResult(transcript, l10n),
                            onRecognitionStarted: controller.clearVoiceParsingError,
                          );
                        }),
                        const SizedBox(height: AppSpacing.medium),
                        Obx(() {
                          final palette = AppColorPalette.of(context);
                          final isArabic =
                              Localizations.localeOf(context).languageCode == 'ar';
                          final isBaseline = controller.isNextReadingBaseline.value;
                          final diff = controller.liveConsumptionDifference;
                          final tier = controller.liveConsumptionTier;
                          final cost = controller.liveEstimatedCostEgp;
                          final tierText = isBaseline
                              ? (isArabic
                                    ? 'قراءة البداية (0.0 ج.م)'
                                    : 'Baseline (0.0 EGP)')
                              : (isArabic
                                    ? 'الشريحة $tier (${cost.toStringAsFixed(1)} ج.م)'
                                    : 'Tier $tier (${cost.toStringAsFixed(1)} EGP)');
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (isBaseline && !controller.isDigitalPrepaidMeter) ...[
                                Container(
                                  key: const ValueKey('reading-baseline-banner'),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.medium,
                                    vertical: AppSpacing.small,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.secondaryContainer.withValues(
                                      alpha: 0.55,
                                    ),
                                    borderRadius: const BorderRadius.all(
                                      AppShapeTokens.medium,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.flag_outlined,
                                        size: 18,
                                        color: palette.secondary,
                                      ),
                                      const SizedBox(width: AppSpacing.small),
                                      Expanded(
                                        child: Text(
                                          isArabic
                                              ? 'قراءة البداية — نقطة الانطلاق لحساب الاستهلاك القادم'
                                              : 'Baseline Reading — Starting Point',
                                          style: AppTypography.textTheme.labelMedium
                                              ?.copyWith(
                                                color: palette.secondary,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.small),
                              ],
                              ReadingConfirmationCard(
                                key: controller.confirmationCardKey,
                                l10n: l10n,
                                initialReading: controller.acceptedReading.value,
                                previousReading: controller
                                    .previousReadingValue
                                    .value
                                    .toStringAsFixed(0),
                                consumptionDifference: diff.toStringAsFixed(1),
                                consumptionTier: tierText,
                                previousReadingDate:
                                    controller.previousReadingDate.value,
                                initialRecordedAt: DateTime.now(),
                                initialNotes: l10n.readingsSampleNotes,
                                onReadingChanged: controller.updateAcceptedReading,
                              ),
                            ],
                          );
                        }),
                        const SizedBox(height: AppSpacing.medium),
                        Obx(
                          () => controller.selectedInputMethod.value != ReadingInputMethod.voice
                              ? ReadingVoiceInputInvitation(
                                  l10n: l10n,
                                  onPressed: () =>
                                      controller.selectInputMethod(ReadingInputMethod.voice),
                                )
                              : const SizedBox.shrink(),
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        ReadingSafetyNotice(l10n: l10n),
                        const SizedBox(height: AppSpacing.medium),
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.micro),
                          child: AppButton(
                            key: const ValueKey('reading-review-confirm'),
                            expand: true,
                            onPressed: () async {
                              final saved = await controller.saveConfirmedReading();
                              if (!context.mounted) return;
                              final isArabic =
                                  Localizations.localeOf(context).languageCode == 'ar';
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      saved
                                          ? (isArabic
                                                ? 'تم حفظ القراءة بنجاح'
                                                : 'Reading saved')
                                          : l10n.readingsVoiceInvalidNumber,
                                    ),
                                  ),
                                );
                            },
                            leadingIcon: const Icon(Icons.task_alt, size: 20),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 52),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.medium,
                              ),
                              backgroundColor: AppColorPalette.of(context).primaryContainer,
                              foregroundColor: AppColorPalette.of(context).onPrimary,
                              elevation: 4,
                              shadowColor: AppColorPalette.of(
                                context,
                              ).primary.withValues(alpha: 0.2),
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(AppShapeTokens.large),
                              ),
                              textStyle: AppTypography.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            child: Flexible(
                              child: Text(
                                l10n.readingsReviewConfirm,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: AppBottomNavigationBar.primary(context, currentIndex: 1),
        ),
      ),
    );
  }
}
