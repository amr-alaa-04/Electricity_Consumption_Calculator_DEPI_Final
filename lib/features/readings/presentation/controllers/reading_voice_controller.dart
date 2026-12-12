import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../services/reading_speech_service.dart';

enum VoiceLanguage { arabic, english }

enum VoiceError { permissionDenied, unavailable, recognition }

/// Binding that lazily registers [ReadingVoiceController].
class ReadingVoiceBinding extends Bindings {
  ReadingVoiceBinding({this.speechService});

  final ReadingSpeechService? speechService;

  @override
  void dependencies() {
    Get.lazyPut<ReadingVoiceController>(
      () => ReadingVoiceController(speechService: speechService),
    );
  }
}

/// Manages speech recognition lifecycle and reactive voice input state.
class ReadingVoiceController extends GetxController {
  ReadingVoiceController({ReadingSpeechService? speechService})
    : _speechService = speechService ?? ReadingSpeechService();

  final ReadingSpeechService _speechService;

  bool _didInitialize = false;
  VoiceLanguage _requestedLanguage = VoiceLanguage.english;

  final isInitializing = true.obs;
  final isStarting = false.obs;
  final isListening = false.obs;
  final selectedLanguage = Rxn<VoiceLanguage>();
  final fallbackFrom = Rxn<VoiceLanguage>();
  final error = Rxn<VoiceError>();
  final recognizedText = ''.obs;

  bool get isServiceAvailable => _speechService.isAvailable;

  List<VoiceLanguage> get supportedLanguages => [
    if (_speechService.resolveLocaleId('ar-EG') != null) VoiceLanguage.arabic,
    if (_speechService.resolveLocaleId('en-US') != null) VoiceLanguage.english,
  ];

  String? get activeLocaleId {
    final language = selectedLanguage.value;
    if (language == null) return null;
    return _speechService.resolveLocaleId(
      language == VoiceLanguage.arabic ? 'ar-EG' : 'en-US',
    );
  }

  void ensureInitialized(Locale locale) {
    if (_didInitialize) return;
    _didInitialize = true;
    _requestedLanguage = locale.languageCode == 'ar'
        ? VoiceLanguage.arabic
        : VoiceLanguage.english;
    unawaited(_initializeSpeech());
  }

  Future<void> _initializeSpeech() async {
    final available = await _speechService.initialize(
      onError: _onSpeechError,
      onStatusChanged: _onListeningChanged,
    );
    if (isClosed) {
      await _speechService.dispose();
      return;
    }

    final languages = supportedLanguages;
    isInitializing.value = false;
    if (!available) {
      error.value = _errorFor(_speechService.lastErrorMessage, duringInitialization: true);
      selectedLanguage.value = null;
      return;
    }

    if (languages.isEmpty) {
      selectedLanguage.value = null;
      fallbackFrom.value = null;
      return;
    }

    if (languages.contains(_requestedLanguage)) {
      selectedLanguage.value = _requestedLanguage;
    } else {
      selectedLanguage.value = languages.first;
      fallbackFrom.value = _requestedLanguage;
    }
  }

  void _onSpeechError(String message) {
    if (isClosed) return;
    isListening.value = false;
    isStarting.value = false;
    error.value = _errorFor(message);
  }

  void _onListeningChanged(bool listening) {
    if (isClosed) return;
    isListening.value = listening;
    if (listening) isStarting.value = false;
  }

  VoiceError _errorFor(String? message, {bool duringInitialization = false}) {
    final normalizedMessage = message?.toLowerCase() ?? '';
    if (normalizedMessage.contains('permission')) {
      return VoiceError.permissionDenied;
    }
    return duringInitialization ? VoiceError.unavailable : VoiceError.recognition;
  }

  Future<void> startListening({
    VoidCallback? onRecognitionStarted,
    ValueChanged<String>? onFinalResult,
  }) async {
    isStarting.value = true;
    error.value = null;
    recognizedText.value = '';
    onRecognitionStarted?.call();

    await _speechService.startListening(
      localeId: activeLocaleId,
      onResult: (text, isFinal) {
        if (isClosed) return;
        recognizedText.value = text;
        if (isFinal) onFinalResult?.call(text);
      },
    );

    if (!isClosed) isStarting.value = false;
  }

  Future<void> stopListening() async {
    await _speechService.stopListening();
    if (!isClosed) isStarting.value = false;
  }

  void selectLanguage(VoiceLanguage language) {
    if (isListening.value || isStarting.value || language == selectedLanguage.value) {
      return;
    }
    selectedLanguage.value = language;
    fallbackFrom.value = null;
    recognizedText.value = '';
    error.value = null;
  }

  void retryInitialization() {
    if (isInitializing.value) return;
    isInitializing.value = true;
    error.value = null;
    recognizedText.value = '';
    unawaited(_initializeSpeech());
  }

  @override
  void onClose() {
    unawaited(_speechService.dispose());
    super.onClose();
  }
}
