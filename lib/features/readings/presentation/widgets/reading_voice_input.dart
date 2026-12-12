import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_shape_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/surfaces/app_surface_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../services/reading_speech_service.dart';
import '../controllers/reading_voice_controller.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class ReadingVoiceInput extends StatefulWidget {
  const ReadingVoiceInput({
    required this.l10n,
    this.speechService,
    this.onFinalResult,
    this.onRecognitionStarted,
    this.resultError,
    super.key,
  });

  final AppLocalizations l10n;

  /// Allows the owning feature or a test to provide a configured service.
  /// This widget owns its recognition session and cancels it when removed.
  final ReadingSpeechService? speechService;
  final ValueChanged<String>? onFinalResult;
  final VoidCallback? onRecognitionStarted;
  final String? resultError;

  @override
  State<ReadingVoiceInput> createState() => _ReadingVoiceInputState();
}

class _ReadingVoiceInputState extends State<ReadingVoiceInput> {
  late ReadingVoiceController _controller;

  AppLocalizations get l10n => widget.l10n;
  ValueChanged<String>? get onFinalResult => widget.onFinalResult;
  VoidCallback? get onRecognitionStarted => widget.onRecognitionStarted;
  String? get resultError => widget.resultError;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<ReadingVoiceController>()) {
      Get.delete<ReadingVoiceController>(force: true);
    }
    _controller = Get.put<ReadingVoiceController>(
      ReadingVoiceController(speechService: widget.speechService),
    );
  }

  @override
  void dispose() {
    if (Get.isRegistered<ReadingVoiceController>() &&
        identical(Get.find<ReadingVoiceController>(), _controller)) {
      Get.delete<ReadingVoiceController>(force: true);
    }
    super.dispose();
  }

  String _languageLabel(VoiceLanguage language) => language == VoiceLanguage.arabic
      ? l10n.readingsVoiceLanguageArabic
      : l10n.readingsVoiceLanguageEnglish;

  @override
  Widget build(BuildContext context) {
    final controller = _controller
      ..ensureInitialized(Localizations.localeOf(context));

    return AppSurfaceCard(
      key: const ValueKey('reading-voice-input'),
      padding: const EdgeInsets.all(AppSpacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.mic_none, color: AppColorPalette.of(context).primary, size: 24),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.readingsVoiceTitle,
                      style: AppTypography.textTheme.titleLarge?.copyWith(
                        color: AppColorPalette.of(context).primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.micro),
                    Text(
                      l10n.readingsVoicePrompt,
                      style: AppTypography.textTheme.bodySmall?.copyWith(
                        color: AppColorPalette.of(context).onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          Obx(() {
            final isInitializing = controller.isInitializing.value;
            final supportedLanguages = controller.supportedLanguages;
            final error = controller.error.value;

            if (isInitializing) {
              return _buildInitializingState(context);
            }
            if (!controller.isServiceAvailable) {
              return _buildFailureState(context, controller, error ?? VoiceError.unavailable);
            }
            if (supportedLanguages.isEmpty) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildMessage(
                    context,
                    icon: Icons.language,
                    message: l10n.readingsVoiceLanguagesUnsupported,
                    isError: true,
                  ),
                  const SizedBox(height: AppSpacing.small),
                  AppButton(
                    key: const ValueKey('reading-voice-retry'),
                    variant: AppButtonVariant.text,
                    onPressed: controller.retryInitialization,
                    child: Text(l10n.readingsVoiceRetry),
                  ),
                ],
              );
            }

            final selectedLanguage = controller.selectedLanguage.value;
            final activeLocaleId = controller.activeLocaleId;
            final fallbackFrom = controller.fallbackFrom.value;
            final isListening = controller.isListening.value;
            final isStarting = controller.isStarting.value;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (supportedLanguages.length > 1 && selectedLanguage != null) ...[
                  _buildLanguageSelector(
                    context,
                    controller,
                    supportedLanguages,
                    selectedLanguage,
                    isListening: isListening,
                    isStarting: isStarting,
                  ),
                  const SizedBox(height: AppSpacing.small),
                ],
                if (selectedLanguage != null && activeLocaleId != null)
                  _buildActiveLanguage(
                    context,
                    _languageLabel(selectedLanguage),
                    activeLocaleId,
                  ),
                if (fallbackFrom != null && selectedLanguage != null) ...[
                  const SizedBox(height: AppSpacing.small),
                  _buildMessage(
                    context,
                    icon: Icons.info_outline,
                    message: l10n.readingsVoiceLanguageFallback(
                      _languageLabel(fallbackFrom),
                      _languageLabel(selectedLanguage),
                    ),
                  ),
                ],
                if (isListening) ...[
                  const SizedBox(height: AppSpacing.small),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.readingsVoiceListening,
                      style: AppTypography.textTheme.bodySmall?.copyWith(
                        color: AppColorPalette.of(context).primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                if (error != null) ...[
                  const SizedBox(height: AppSpacing.small),
                  _buildErrorMessage(context, error),
                ],
                if (resultError != null) ...[
                  const SizedBox(height: AppSpacing.small),
                  _buildMessage(
                    context,
                    icon: Icons.error_outline,
                    message: resultError!,
                    isError: true,
                  ),
                ],
                const SizedBox(height: AppSpacing.medium),
                AppButton(
                  key: const ValueKey('reading-voice-action'),
                  expand: true,
                  variant: isListening ? AppButtonVariant.secondary : AppButtonVariant.primary,
                  isLoading: isStarting,
                  onPressed: isStarting
                      ? null
                      : isListening
                      ? controller.stopListening
                      : () => controller.startListening(
                          onRecognitionStarted: onRecognitionStarted,
                          onFinalResult: onFinalResult,
                        ),
                  leadingIcon: Icon(
                    isListening ? Icons.stop_circle_outlined : Icons.mic,
                    size: 20,
                  ),
                  child: Text(isListening ? l10n.readingsVoiceStop : l10n.readingsVoiceStart),
                ),
                const SizedBox(height: AppSpacing.medium),
                _buildTranscript(context, controller),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInitializingState(BuildContext context) => Row(
    children: [
      SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColorPalette.of(context).primary,
        ),
      ),
      const SizedBox(width: AppSpacing.small),
      Expanded(
        child: Text(
          l10n.readingsVoiceInitializing,
          style: AppTypography.textTheme.bodyMedium?.copyWith(
            color: AppColorPalette.of(context).onSurfaceVariant,
          ),
        ),
      ),
    ],
  );

  Widget _buildFailureState(
    BuildContext context,
    ReadingVoiceController controller,
    VoiceError error,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _buildErrorMessage(context, error),
      const SizedBox(height: AppSpacing.small),
      AppButton(
        key: const ValueKey('reading-voice-retry'),
        variant: AppButtonVariant.text,
        onPressed: controller.retryInitialization,
        child: Text(l10n.readingsVoiceRetry),
      ),
    ],
  );

  Widget _buildErrorMessage(BuildContext context, VoiceError error) {
    final message = switch (error) {
      VoiceError.permissionDenied => l10n.readingsVoicePermissionDenied,
      VoiceError.unavailable => l10n.readingsVoiceUnavailable,
      VoiceError.recognition => l10n.readingsVoiceError,
    };
    return _buildMessage(
      context,
      icon: Icons.error_outline,
      message: message,
      isError: true,
    );
  }

  Widget _buildMessage(
    BuildContext context, {
    required IconData icon,
    required String message,
    bool isError = false,
  }) => Container(
    padding: const EdgeInsets.all(AppSpacing.small),
    decoration: BoxDecoration(
      color: isError
          ? AppColorPalette.of(context).errorContainer
          : AppColorPalette.of(context).surfaceContainerLow,
      borderRadius: const BorderRadius.all(AppShapeTokens.medium),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: isError
              ? AppColorPalette.of(context).error
              : AppColorPalette.of(context).secondary,
        ),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: Text(
            message,
            style: AppTypography.textTheme.bodySmall?.copyWith(
              color: isError
                  ? AppColorPalette.of(context).error
                  : AppColorPalette.of(context).onSurfaceVariant,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildLanguageSelector(
    BuildContext context,
    ReadingVoiceController controller,
    List<VoiceLanguage> languages,
    VoiceLanguage selectedLanguage, {
    required bool isListening,
    required bool isStarting,
  }) => Semantics(
    label: l10n.readingsVoiceLanguageSelector,
    child: SegmentedButton<VoiceLanguage>(
      key: const ValueKey('reading-voice-language-selector'),
      showSelectedIcon: false,
      segments: [
        for (final language in languages)
          ButtonSegment<VoiceLanguage>(
            value: language,
            label: Text(_languageLabel(language)),
          ),
      ],
      selected: {selectedLanguage},
      onSelectionChanged: isListening || isStarting
          ? null
          : (selection) => controller.selectLanguage(selection.first),
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size.fromHeight(44)),
        textStyle: WidgetStatePropertyAll(AppTypography.textTheme.labelMedium),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColorPalette.of(context).onPrimary
              : AppColorPalette.of(context).primary,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColorPalette.of(context).primary
              : AppColorPalette.of(context).surfaceContainerLowest,
        ),
        side: WidgetStatePropertyAll(
          BorderSide(color: AppColorPalette.of(context).secondary.withValues(alpha: 0.35)),
        ),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(AppShapeTokens.medium),
          ),
        ),
      ),
    ),
  );

  Widget _buildActiveLanguage(
    BuildContext context,
    String language,
    String localeId,
  ) => Semantics(
    key: const ValueKey('reading-voice-active-language'),
    liveRegion: true,
    child: Text(
      l10n.readingsVoiceActiveLanguage(language, localeId),
      textAlign: TextAlign.start,
      style: AppTypography.textTheme.labelMedium?.copyWith(
        color: AppColorPalette.of(context).onSurfaceVariant,
      ),
    ),
  );

  Widget _buildTranscript(BuildContext context, ReadingVoiceController controller) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        l10n.readingsVoiceRecognizedText,
        style: AppTypography.textTheme.labelLarge?.copyWith(
          color: AppColorPalette.of(context).primary,
        ),
      ),
      const SizedBox(height: AppSpacing.micro),
      Semantics(
        liveRegion: true,
        child: Container(
          key: const ValueKey('reading-voice-transcript'),
          constraints: const BoxConstraints(minHeight: 52),
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.small),
          decoration: BoxDecoration(
            color: AppColorPalette.of(context).surfaceContainerLow,
            borderRadius: const BorderRadius.all(AppShapeTokens.medium),
          ),
          alignment: AlignmentDirectional.centerStart,
          child: Obx(() {
            final text = controller.recognizedText.value;
            return Text(
              text.isEmpty ? l10n.readingsVoiceWaitingForText : text,
              style: AppTypography.textTheme.bodyMedium?.copyWith(
                color: text.isEmpty
                    ? AppColorPalette.of(context).onSurfaceVariant
                    : AppColorPalette.of(context).onSurface,
              ),
            );
          }),
        ),
      ),
    ],
  );
}
