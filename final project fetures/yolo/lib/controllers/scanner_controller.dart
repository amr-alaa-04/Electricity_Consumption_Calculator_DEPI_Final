import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../services/meter_preprocessor.dart';
import '../services/yolo_meter_detector.dart';
import '../views/widgets/verification_bottom_sheet.dart';

/// GetX controller managing camera feed, torch state, ROI cropping, and detection pipeline.
class ScannerController extends GetxController {
  CameraController? cameraController;
  final RxBool isCameraInitialized = false.obs;
  final RxBool isTorchOn = false.obs;
  final RxBool isProcessing = false.obs;
  final RxString statusMessage = 'Align mechanical meter inside frame'.obs;

  final YoloMeterDetector _detector = YoloMeterDetector();
  final ImagePicker _picker = ImagePicker();

  // Screen size and ROI bounds (calculated when view renders)
  Rect roiRect = Rect.zero;
  Size previewSize = Size.zero;

  @override
  void onInit() {
    super.onInit();
    _initializePipeline();
  }

  @override
  void onClose() {
    cameraController?.dispose();
    _detector.dispose();
    super.onClose();
  }

  Future<void> _initializePipeline() async {
    // 1. Initialize YOLOv8 TFLite detector
    await _detector.initialize();

    // 2. Initialize Camera
    await _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        statusMessage.value = 'No camera found. Use Gallery Import for testing.';
        return;
      }

      // Pick back-facing camera
      final backCamera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      cameraController = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid ? ImageFormatGroup.jpeg : ImageFormatGroup.bgra8888,
      );

      await cameraController!.initialize();
      isCameraInitialized.value = true;
      statusMessage.value = 'Ready. Position drums in the frame.';
    } catch (e) {
      debugPrint('[ScannerController] Camera init error: $e');
      statusMessage.value = 'Camera unavailable. Use Gallery import.';
    }
  }

  /// Toggles flashlight / torch mode for reading meters in dark stairwells.
  Future<void> toggleTorch() async {
    if (cameraController == null || !cameraController!.value.isInitialized) return;

    try {
      if (isTorchOn.value) {
        await cameraController!.setFlashMode(FlashMode.off);
        isTorchOn.value = false;
      } else {
        await cameraController!.setFlashMode(FlashMode.torch);
        isTorchOn.value = true;
      }
    } catch (e) {
      debugPrint('[ScannerController] Torch toggle error: $e');
    }
  }

  /// Updates current layout geometry to compute exact ROI box (4.5:1 aspect ratio).
  void updateLayout(Size size) {
    previewSize = size;
    // 4.5:1 aspect ratio matching mechanical meter rotating drums
    final roiWidth = size.width * 0.90;
    final roiHeight = roiWidth / 4.5;
    final left = (size.width - roiWidth) / 2.0;
    final top = (size.height - roiHeight) / 2.0;

    roiRect = Rect.fromLTWH(left, top, roiWidth, roiHeight);
  }

  /// Captures camera image and executes offline detection pipeline.
  Future<void> captureAndScan() async {
    if (isProcessing.value) return;

    if (cameraController == null || !cameraController!.value.isInitialized) {
      Get.snackbar('Notice', 'Camera not initialized. Please import an image from gallery.');
      return;
    }

    isProcessing.value = true;
    statusMessage.value = 'Reading mechanical drums...';

    try {
      // 1. Capture full picture
      final xFile = await cameraController!.takePicture();
      final fullBytes = await xFile.readAsBytes();

      // 2. Crop strictly to ROI coordinates
      final croppedBytes = _cropToRoi(fullBytes);

      // 3. Save cropped image temporarily for records
      final tempDir = await getTemporaryDirectory();
      final tempCropPath = p.join(tempDir.path, 'meter_crop_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await File(tempCropPath).writeAsBytes(croppedBytes);

      // 4. Run preprocessing + YOLOv8 detection
      await _runDetectionPipeline(croppedBytes, tempCropPath);
    } catch (e) {
      debugPrint('[ScannerController] Capture/Scan error: $e');
      Get.snackbar('Scan Error', 'Could not process meter image: $e');
    } finally {
      isProcessing.value = false;
      statusMessage.value = 'Ready. Position drums in the frame.';
    }
  }

  /// Imports an image from the photo gallery for testing.
  Future<void> pickFromGallery() async {
    if (isProcessing.value) return;

    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      isProcessing.value = true;
      statusMessage.value = 'Analyzing gallery image...';

      final fullBytes = await picked.readAsBytes();
      final croppedBytes = _cropToRoi(fullBytes);

      await _runDetectionPipeline(croppedBytes, picked.path);
    } catch (e) {
      debugPrint('[ScannerController] Gallery pick error: $e');
      Get.snackbar('Error', 'Failed to load image: $e');
    } finally {
      isProcessing.value = false;
      statusMessage.value = 'Ready. Position drums in the frame.';
    }
  }

  /// Crops the captured full-frame image strictly to the active 4.5:1 ROI box.
  Uint8List _cropToRoi(Uint8List imageBytes) {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) return imageBytes;

    final imgW = decoded.width;
    final imgH = decoded.height;

    // Map screen ROI proportions to image coordinates
    // If layout hasn't been set yet, take center 4.5:1 slice
    double normLeft = 0.05;
    double normTop = 0.40;
    double normW = 0.90;
    double normH = 0.20;

    if (previewSize.width > 0 && previewSize.height > 0 && roiRect != Rect.zero) {
      normLeft = roiRect.left / previewSize.width;
      normTop = roiRect.top / previewSize.height;
      normW = roiRect.width / previewSize.width;
      normH = roiRect.height / previewSize.height;
    }

    final cropX = (normLeft * imgW).round().clamp(0, imgW - 1);
    final cropY = (normTop * imgH).round().clamp(0, imgH - 1);
    final cropW = (normW * imgW).round().clamp(1, imgW - cropX);
    final cropH = (normH * imgH).round().clamp(1, imgH - cropY);

    final cropped = img.copyCrop(decoded, x: cropX, y: cropY, width: cropW, height: cropH);
    return Uint8List.fromList(img.encodeJpg(cropped, quality: 92));
  }

  /// Preprocessing -> TFLite Inference -> Verification Bottom Sheet
  Future<void> _runDetectionPipeline(Uint8List croppedBytes, String imagePath) async {
    // 1. Lightweight OpenCV Preprocessing (CLAHE + Letterbox 320x320)
    final preprocessed = await MeterPreprocessor.preprocess(
      rawImageBytes: croppedBytes,
      targetSize: 320,
      claheClipLimit: 2.0,
      claheGridSize: 8,
    );

    // 2. YOLOv8 TFLite Inference & Left-to-Right Sorting
    final scanResult = await _detector.detectDigits(preprocessed);

    // If exactly 6 digits are not found, do not output reading and prompt user to retake
    if (scanResult.detections.length != 6) {
      Get.snackbar(
        'قراءة غير مكتملة — Retake',
        'تم رصد ${scanResult.detections.length} من 6 أرقام. يرجى إعادة الالتقاط وتوسيط العداد جيداً.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        icon: const Icon(Icons.refresh, color: Colors.white),
        duration: const Duration(seconds: 4),
      );
      statusMessage.value = 'تم رصد ${scanResult.detections.length}/6 فقط — يرجى إعادة الالتقاط (Retake)';
      return;
    }

    // 3. Open Verification Bottom Sheet
    Get.bottomSheet(
      VerificationBottomSheet(
        croppedImageBytes: croppedBytes,
        imagePath: imagePath,
        scanResult: scanResult,
      ),
      isScrollControlled: true,
      enableDrag: true,
    );
  }
}
