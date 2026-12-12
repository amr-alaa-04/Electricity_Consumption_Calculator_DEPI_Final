import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../services/reading_ocr_service.dart';
import '../../services/yolo_isolate_worker.dart';

/// Binding that lazily registers [ReadingScannerController].
class ReadingScannerBinding extends Bindings {
  ReadingScannerBinding({this.worker});

  final YoloIsolateWorker? worker;

  @override
  void dependencies() {
    Get.lazyPut<ReadingScannerController>(
      () => ReadingScannerController(worker: worker),
    );
  }
}

/// Manages scan-line animations, camera lifecycle, and persistent-isolate YOLO capture.
class ReadingScannerController extends GetxController with GetTickerProviderStateMixin {
  ReadingScannerController({
    YoloIsolateWorker? worker,
    this.autoScanInterval = const Duration(milliseconds: 450),
    this.requiredConsecutiveMatches = 2,
  }) : _worker = worker ?? YoloIsolateWorker();

  final YoloIsolateWorker _worker;
  final Duration autoScanInterval;
  final int requiredConsecutiveMatches;

  late final AnimationController scanController;
  late final AnimationController pulseController;
  late final Animation<double> scanPosition;
  late final Animation<double> bracketOpacity;

  CameraController? cameraController;
  final isCameraInitialized = false.obs;
  final isTorchOn = false.obs;
  RxBool get isFlashOn => isTorchOn;
  final isCapturing = false.obs;
  final scannerError = RxnString();

  bool _isInitializingCamera = false;
  Timer? _autoScanTimer;
  bool _isProcessingFrame = false;
  bool _hasLockedReading = false;
  String? _lastCandidateReading;
  int _consecutiveMatches = 0;

  bool get isAutoScanning => _autoScanTimer?.isActive ?? false;

  @override
  void onInit() {
    super.onInit();
    scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
    pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    scanPosition = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.08, end: 0.88), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.88, end: 0.08), weight: 1),
    ]).animate(scanController);
    bracketOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.35, end: 0.75), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.75, end: 0.35), weight: 1),
    ]).animate(pulseController);
  }

  /// Lazily initializes the persistent YOLO worker isolate and hardware camera.
  /// Returns `true` if the camera is initialized and ready for scanning.
  Future<bool> ensureCameraInitialized() async {
    if (isClosed) return false;
    if (isCameraInitialized.value) return true;
    if (_isInitializingCamera) return false;
    _isInitializingCamera = true;
    try {
      await _worker.initialize();
      if (isClosed) return false;
      final cameras = await availableCameras();
      if (cameras.isEmpty || isClosed) {
        if (!isClosed) {
          scannerError.value = 'No camera available on this device.';
        }
        return false;
      }

      final backCamera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup:
            !kIsWeb && Platform.isIOS ? ImageFormatGroup.bgra8888 : ImageFormatGroup.jpeg,
      );

      await controller.initialize();
      if (isClosed) {
        await controller.dispose();
        return false;
      }

      cameraController = controller;
      isCameraInitialized.value = true;
      scannerError.value = null;
      debugPrint('[YOLO] Camera initialized (${controller.value.previewSize})');
      return true;
    } catch (error) {
      if (!isClosed) {
        scannerError.value = error.toString();
      }
      debugPrint('[YOLO] Camera unavailable: $error');
      return false;
    } finally {
      _isInitializingCamera = false;
    }
  }

  /// Starts the hands-free periodic auto-scan loop backed by the persistent worker isolate.
  void startAutoScan({required ValueChanged<MeterOcrScanResult> onLocked}) {
    stopAutoScan();
    _hasLockedReading = false;
    _lastCandidateReading = null;
    _consecutiveMatches = 0;

    _autoScanTimer = Timer.periodic(
      autoScanInterval,
      (_) => _runAutoScanTick(onLocked: onLocked),
    );
  }

  Future<void> _runAutoScanTick({
    required ValueChanged<MeterOcrScanResult> onLocked,
  }) async {
    if (isClosed ||
        _hasLockedReading ||
        _isProcessingFrame ||
        _worker.isBusy ||
        !isCameraInitialized.value) {
      return;
    }

    _isProcessingFrame = true;
    try {
      final result = await captureAndInferOnWorker();
      if (result == null || isClosed || _hasLockedReading) return;

      final isSixDigits =
          !result.isFallback &&
          result.readingString.length == 6 &&
          result.detections.length == 6;

      if (!isSixDigits) {
        _lastCandidateReading = null;
        _consecutiveMatches = 0;
        return;
      }

      if (_lastCandidateReading == result.readingString) {
        _consecutiveMatches += 1;
      } else {
        _lastCandidateReading = result.readingString;
        _consecutiveMatches = 1;
      }

      debugPrint(
        '[YOLO] Auto-scan 6-digit candidate="${result.readingString}" hits=$_consecutiveMatches/$requiredConsecutiveMatches',
      );

      if (_consecutiveMatches < requiredConsecutiveMatches) return;

      _hasLockedReading = true;
      stopAutoScan();
      debugPrint('[YOLO] Auto-capture locked: "${result.readingString}"');
      try {
        await HapticFeedback.heavyImpact();
      } catch (_) {
        // Ignore haptic failures on unsupported devices.
      }
      onLocked(result);
    } catch (error) {
      debugPrint('[YOLO] Auto-scan tick error: $error');
    } finally {
      _isProcessingFrame = false;
    }
  }

  /// Captures a single JPEG frame and runs all decoding, ROI cropping, and TFLite
  /// inference inside the persistent background worker isolate.
  Future<MeterOcrScanResult?> captureAndInferOnWorker() async {
    final controller = cameraController;
    if (isClosed ||
        controller == null ||
        !controller.value.isInitialized ||
        isCapturing.value) {
      return null;
    }

    isCapturing.value = true;
    XFile? xFile;
    try {
      xFile = await controller.takePicture();
      if (isClosed) return null;
      final bytes = await xFile.readAsBytes();
      if (isClosed) return null;
      return await _worker.inferJpegBytes(bytes, cropRoi: true);
    } catch (error) {
      if (!isClosed) {
        scannerError.value = error.toString();
      }
      debugPrint('[YOLO] Capture error: $error');
      return null;
    } finally {
      if (xFile != null && xFile.path.isNotEmpty) {
        unawaited(
          File(xFile.path).delete().catchError((_) => File(xFile!.path)),
        );
      }
      if (!isClosed) isCapturing.value = false;
    }
  }

  /// Stops the periodic auto-scan timer immediately.
  void stopAutoScan() {
    _autoScanTimer?.cancel();
    _autoScanTimer = null;
  }

  /// Computes the 4.5:1 meter drum ROI rectangle for the given viewport [size].
  Rect computeRoiRect(Size size) {
    final roiWidth = size.width * 0.90;
    final roiHeight = roiWidth / 4.5;
    final left = (size.width - roiWidth) / 2.0;
    final top = (size.height - roiHeight) / 2.0;
    return Rect.fromLTWH(left, top, roiWidth, roiHeight);
  }

  /// Resets scanner error/lock state and re-initializes the camera & worker if needed.
  Future<void> resetScanner() async {
    scannerError.value = null;
    _hasLockedReading = false;
    _lastCandidateReading = null;
    _consecutiveMatches = 0;
    await ensureCameraInitialized();
  }

  /// Alias for [toggleTorch] used by [ReadingsScreen] and [MeterScannerScreen].
  Future<void> toggleFlash() => toggleTorch();

  /// Toggles camera flash/torch when a live camera is active.
  Future<void> toggleTorch() async {
    final controller = cameraController;
    if (controller == null || !controller.value.isInitialized) return;

    try {
      final next = !isTorchOn.value;
      await controller.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      isTorchOn.value = next;
    } catch (error) {
      debugPrint('[YOLO] Torch toggle error: $error');
    }
  }

  @override
  void onClose() {
    stopAutoScan();
    _worker.dispose();
    final cam = cameraController;
    cameraController = null;
    isCameraInitialized.value = false;
    if (cam != null) {
      if (isTorchOn.value && cam.value.isInitialized) {
        isTorchOn.value = false;
        unawaited(
          cam.setFlashMode(FlashMode.off).catchError((_) {}).whenComplete(() {
            unawaited(cam.dispose());
          }),
        );
      } else {
        unawaited(cam.dispose());
      }
    }
    scanController.dispose();
    pulseController.dispose();
    super.onClose();
  }
}
