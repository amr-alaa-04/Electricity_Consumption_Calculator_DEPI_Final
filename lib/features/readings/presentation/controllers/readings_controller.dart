import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../analytics/presentation/controllers/analytics_controller.dart';
import '../../../appliances/presentation/controllers/appliances_controller.dart';
import '../../../bill_breakdown/presentation/controllers/bill_breakdown_controller.dart';
import '../../../budget/presentation/controllers/budget_management_controller.dart';
import '../../../budget/services/egyptian_tariff_solver.dart';
import '../../data/repositories/floor_reading_history_repository.dart';
import '../../domain/entities/reading_record.dart' as domain_reading;
import '../../services/reading_number_parser.dart';
import '../../services/reading_ocr_service.dart';
import '../widgets/reading_input_methods.dart';
import 'reading_confirmation_controller.dart';
import 'reading_history_controller.dart';
import 'reading_scanner_controller.dart';

/// Binding that lazily registers [ReadingsController] for the readings flow.
class ReadingsBinding extends Bindings {
  ReadingsBinding({
    this.initialInputMethod = ReadingInputMethod.camera,
    this.ocrService,
  });

  final ReadingInputMethod initialInputMethod;
  final ReadingOcrService? ocrService;

  @override
  void dependencies() {
    Get.lazyPut<ReadingsController>(
      () => ReadingsController(
        initialInputMethod: initialInputMethod,
        ocrService: ocrService,
      ),
      fenix: false,
    );
  }
}

/// Manages active input method, OCR recognition state, accepted reading value, and voice parse errors.
class ReadingsController extends GetxController {
  ReadingsController({
    this.initialInputMethod = ReadingInputMethod.camera,
    ReadingOcrService? ocrService,
  }) : _ocrService = ocrService ?? ReadingOcrService();

  final ReadingInputMethod initialInputMethod;
  final ReadingOcrService _ocrService;

  late final Rx<ReadingInputMethod> selectedInputMethod;
  final RxString acceptedReading = ''.obs;
  final RxnString voiceParsingError = RxnString();

  final RxBool isOcrProcessing = false.obs;
  final RxnString ocrErrorMessage = RxnString();
  final Rxn<MeterOcrScanResult> lastOcrResult = Rxn<MeterOcrScanResult>();
  final RxString detectedReadingDigits = ''.obs;
  final RxString detectedReadingFraction = ''.obs;
  final RxInt ocrAccuracyPercent = 0.obs;

  final GlobalKey confirmationCardKey = GlobalKey();
  final ImagePicker _imagePicker = ImagePicker();
  final ImageCropper _imageCropper = ImageCropper();

  final RxDouble previousReadingValue = 0.0.obs;
  final Rx<DateTime> previousReadingDate = DateTime.now().obs;
  final RxBool isNextReadingBaseline = true.obs;
  final RxDouble cycleKwhBefore = 0.0.obs;
  final RxInt billingCycleStartDay = 1.obs;
  final RxString activeMeterName = ''.obs;
  final RxString activeMeterNumber = ''.obs;
  final RxInt activeMeterId = 1.obs;
  final RxString activeMeterType = 'mechanical'.obs;
  bool _isSaving = false;

  bool get isDigitalPrepaidMeter => activeMeterType.value == 'digital';

  double get liveConsumptionDifference {
    if (isNextReadingBaseline.value) return 0.0;
    final normalized = MeterDigitDetection.convertToWestern(
      acceptedReading.value.trim(),
    ).replaceAll(',', '');
    final current = double.tryParse(normalized);
    if (current == null || !current.isFinite) return 0.0;
    return (current - previousReadingValue.value).clamp(0.0, double.infinity);
  }

  int get liveConsumptionTier {
    if (isNextReadingBaseline.value) return 1;
    return _tierForKwh(cycleKwhBefore.value + liveConsumptionDifference);
  }

  double get liveEstimatedCostEgp {
    if (isNextReadingBaseline.value) return 0.0;
    final delta = liveConsumptionDifference;
    if (delta <= 0) return 0.0;
    const solver = EgyptianTariffSolver.defaultEgyptianResidential;
    final before = cycleKwhBefore.value;
    final after = before + delta;
    return (solver.kwhToCost(after) - solver.kwhToCost(before)).clamp(
      0.0,
      double.infinity,
    );
  }

  @override
  void onInit() {
    super.onInit();
    selectedInputMethod = initialInputMethod.obs;
    _initializeOcr();
    _loadLatestReadingFromDb();
  }

  Future<void> refreshActiveMeter() async {
    await _loadLatestReadingFromDb();
    if (Get.isRegistered<ReadingHistoryController>()) {
      unawaited(Get.find<ReadingHistoryController>().refreshForActiveMeter());
    }
    if (Get.isRegistered<AppliancesController>()) {
      unawaited(Get.find<AppliancesController>().refreshForActiveMeter());
    }
    if (Get.isRegistered<AnalyticsController>()) {
      unawaited(Get.find<AnalyticsController>().loadDashboardData());
    }
    if (Get.isRegistered<BudgetManagementController>()) {
      unawaited(Get.find<BudgetManagementController>().loadBudget());
    }
  }

  Future<void> _loadLatestReadingFromDb() async {
    if (!Get.isRegistered<AppDatabase>()) return;
    try {
      final db = Get.find<AppDatabase>();
      final meter = await db.meterDao.getActiveMeter();
      if (isClosed) return;
      activeMeterName.value = meter?.label ?? '';
      activeMeterNumber.value = meter?.meterNumber ?? '';
      activeMeterId.value = meter?.id ?? 1;
      activeMeterType.value = meter?.meterType.toLowerCase() ?? 'mechanical';

      final readings = await db.readingDao.getReadingsByMeter(activeMeterId.value);
      final config = await db.budgetDao.getBudgetForMeter(activeMeterId.value);
      if (isClosed) return;
      final cycleDay = (config?.billingCycleStartDay ?? 1).clamp(1, 28);
      billingCycleStartDay.value = cycleDay;

      isNextReadingBaseline.value = readings.isEmpty;
      final latest = readings.firstOrNull;
      if (latest == null) {
        previousReadingValue.value = 0.0;
        previousReadingDate.value = DateTime.now();
        cycleKwhBefore.value = 0.0;
        return;
      }

      previousReadingValue.value = latest.currentReading;
      previousReadingDate.value = DateTime.fromMillisecondsSinceEpoch(
        latest.readingDate,
      );

      final now = DateTime.now();
      final cycleStart = now.day >= cycleDay
          ? DateTime(now.year, now.month, cycleDay)
          : DateTime(now.year, now.month - 1, cycleDay);
      final cycleStartMs = cycleStart.millisecondsSinceEpoch;
      var sum = 0.0;
      for (final r in readings) {
        if (!r.isBaseline &&
            r.readingDate >= cycleStartMs &&
            r.consumptionDifference > 0) {
          sum += r.consumptionDifference;
        }
      }
      cycleKwhBefore.value = sum;
    } catch (error, stackTrace) {
      appLogger.error(
        'Failed to load latest reading from DB',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _initializeOcr() async {
    try {
      await _ocrService.initialize();
    } catch (error) {
      ocrErrorMessage.value = error.toString();
    }
  }

  /// Runs offline YOLO OCR recognition on cropped RGB meter bytes without blocking the UI thread.
  Future<MeterOcrScanResult?> recognizeMeterImage({
    required Uint8List rgbBytes,
    required int width,
    required int height,
  }) async {
    isOcrProcessing.value = true;
    ocrErrorMessage.value = null;
    try {
      final result = await _ocrService.recognizeRgbImage(
        rgbBytes: rgbBytes,
        originalWidth: width,
        originalHeight: height,
      );
      if (isClosed) return null;
      lastOcrResult.value = result;
      if (!result.isFallback && result.readingString.isNotEmpty) {
        detectedReadingDigits.value = result.integerDigits;
        detectedReadingFraction.value = result.fractionDigit;
        ocrAccuracyPercent.value = result.accuracyPercent;
        acceptedReading.value = result.readingString;
        if (result.detections.length == 6 || result.readingString.length == 6) {
          await HapticFeedback.vibrate();
          await HapticFeedback.heavyImpact();
        }
      }
      return result;
    } catch (error) {
      if (!isClosed) {
        ocrErrorMessage.value = error.toString();
      }
      return null;
    } finally {
      if (!isClosed) {
        isOcrProcessing.value = false;
      }
    }
  }

  void resetOcrScan() {
    ocrErrorMessage.value = null;
    lastOcrResult.value = null;
  }

  /// Captures a frame from [scannerController] and runs offline OCR recognition.
  Future<void> captureAndRecognize(
    ReadingScannerController scannerController,
  ) async {
    if (isOcrProcessing.value) return;
    isOcrProcessing.value = true;
    ocrErrorMessage.value = null;
    try {
      final result = await scannerController.captureAndInferOnWorker();
      if (result == null) return;
      handleAutoCapturedReading(result);
    } catch (error) {
      ocrErrorMessage.value = error.toString();
    } finally {
      isOcrProcessing.value = false;
    }
  }

  void selectInputMethod(ReadingInputMethod method) {
    selectedInputMethod.value = method;
    voiceParsingError.value = null;
  }

  void updateAcceptedReading(String reading) {
    acceptedReading.value = reading;
  }

  /// Smoothly scrolls [ReadingConfirmationCard] into view after a scan completes.
  void scrollToConfirmationCard() {
    final ctx = confirmationCardKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      alignment: 0.15,
    );
  }

  /// Picks an image from the gallery, opens a 4.5:1 aspect-locked cropper matching
  /// the camera viewfinder frame, and runs YOLO inference on the cropped result.
  /// Returns `true` if digits were detected, `false` if cancelled or unclear.
  Future<bool?> pickCropAndRecognize({
    required Color toolbarColor,
    required Color toolbarWidgetColor,
    required Color activeControlsColor,
    required String cropTitle,
  }) async {
    XFile? picked;
    try {
      picked = await _imagePicker.pickImage(source: ImageSource.gallery);
    } catch (error) {
      if (!isClosed) ocrErrorMessage.value = error.toString();
      return false;
    }
    if (picked == null || isClosed) return null;

    CroppedFile? cropped;
    try {
      cropped = await _imageCropper.cropImage(
        sourcePath: picked.path,
        aspectRatio: const CropAspectRatio(ratioX: 4.5, ratioY: 1.0),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: cropTitle,
            toolbarColor: toolbarColor,
            toolbarWidgetColor: toolbarWidgetColor,
            activeControlsWidgetColor: activeControlsColor,
            lockAspectRatio: true,
            hideBottomControls: false,
          ),
          IOSUiSettings(
            title: cropTitle,
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
          ),
        ],
      );
    } catch (error) {
      if (!isClosed) ocrErrorMessage.value = error.toString();
      return false;
    }
    if (cropped == null || isClosed) return null;

    isOcrProcessing.value = true;
    ocrErrorMessage.value = null;
    try {
      final bytes = await cropped.readAsBytes();
      if (isClosed) return null;
      final decoded = await _ocrService.decodeImageFileToRgb(bytes);
      if (decoded == null || isClosed) return false;

      final result = await recognizeMeterImage(
        rgbBytes: decoded.rgbBytes,
        width: decoded.width,
        height: decoded.height,
      );
      if (isClosed) return null;
      if (result != null && result.readingString.isNotEmpty && !result.isFallback) {
        WidgetsBinding.instance.addPostFrameCallback((_) => scrollToConfirmationCard());
        return true;
      }
      return false;
    } catch (error) {
      if (!isClosed) ocrErrorMessage.value = error.toString();
      return false;
    } finally {
      if (!isClosed) isOcrProcessing.value = false;
    }
  }

  /// Populates the active confirmation reading from an auto-locked 6-digit YOLO scan.
  void handleAutoCapturedReading(MeterOcrScanResult result) {
    lastOcrResult.value = result;
    if (result.readingString.isEmpty) return;
    detectedReadingDigits.value = result.integerDigits;
    detectedReadingFraction.value = result.fractionDigit;
    ocrAccuracyPercent.value = result.accuracyPercent;
    acceptedReading.value = result.readingString;
    WidgetsBinding.instance.addPostFrameCallback((_) => scrollToConfirmationCard());
  }

  void clearVoiceParsingError() {
    voiceParsingError.value = null;
  }

  void handleVoiceFinalResult(String transcript, AppLocalizations l10n) {
    final result = const ReadingNumberParser().parse(transcript);
    if (result.succeeded) {
      acceptedReading.value = result.value.toString();
      voiceParsingError.value = null;
      return;
    }

    voiceParsingError.value = switch (result.failureReason) {
      ReadingNumberParseFailure.noNumberFound => l10n.readingsVoiceNoNumberDetected,
      ReadingNumberParseFailure.multipleNumbersFound => l10n.readingsVoiceMultipleNumbersDetected,
      ReadingNumberParseFailure.invalidDecimalExpression => l10n.readingsVoiceInvalidDecimal,
      ReadingNumberParseFailure.numberOutOfRange => l10n.readingsVoiceInvalidNumber,
      null => l10n.readingsVoiceInvalidNumber,
    };
  }

  /// Persists the confirmed reading optimistically to local SQLite and enforces 6-month retention.
  Future<bool> saveConfirmedReading() async {
    if (_isSaving) return false;

    final confirmCtrl = Get.isRegistered<ReadingConfirmationController>()
        ? Get.find<ReadingConfirmationController>()
        : null;
    final rawText = (confirmCtrl != null &&
            confirmCtrl.readingController.text.trim().isNotEmpty)
        ? confirmCtrl.readingController.text.trim()
        : acceptedReading.value.trim();
    final normalizedText =
        MeterDigitDetection.convertToWestern(rawText).replaceAll(',', '');
    final currentValue = double.tryParse(normalizedText);
    if (currentValue == null || !currentValue.isFinite || currentValue < 0) {
      return false;
    }
    acceptedReading.value = normalizedText;
    if (!Get.isRegistered<AppDatabase>()) return true;

    _isSaving = true;
    final recordedAt = confirmCtrl?.recordedAt.value ?? DateTime.now();
    final trimmedNotes = confirmCtrl?.notesController.text.trim();
    final notes = (trimmedNotes != null && trimmedNotes.isNotEmpty)
        ? trimmedNotes
        : null;
    final isBaseline = isNextReadingBaseline.value;
    final prevVal = isBaseline ? currentValue : previousReadingValue.value;
    final prevDate = isBaseline ? recordedAt : previousReadingDate.value;
    final daysElapsed = isBaseline
        ? 0
        : recordedAt.difference(prevDate).inDays.clamp(0, 365);
    final consumption =
        isBaseline ? 0.0 : (currentValue - prevVal).clamp(0.0, double.infinity);
    final estimatedCost = isBaseline ? 0.0 : liveEstimatedCostEgp;
    final tier = isBaseline ? 1 : _tierForKwh(cycleKwhBefore.value + consumption);
    final domainMethod = switch (selectedInputMethod.value) {
      ReadingInputMethod.camera => domain_reading.ReadingInputMethod.cameraOcr,
      ReadingInputMethod.manual => domain_reading.ReadingInputMethod.manual,
      ReadingInputMethod.voice => domain_reading.ReadingInputMethod.voice,
    };

    final historyCtrl = Get.isRegistered<ReadingHistoryController>()
        ? Get.find<ReadingHistoryController>()
        : null;
    final prevHistory = historyCtrl?.allRecords.toList(growable: false);
    final prevCycleKwh = cycleKwhBefore.value;
    final meterNumberDisplay =
        activeMeterNumber.value.isNotEmpty ? activeMeterNumber.value : '--';

    // Optimistic UI updates
    previousReadingValue.value = currentValue;
    previousReadingDate.value = recordedAt;
    isNextReadingBaseline.value = false;
    cycleKwhBefore.value = prevCycleKwh + consumption;
    if (historyCtrl != null) {
      final cycle =
          '${recordedAt.month.toString().padLeft(2, '0')}/${recordedAt.year}';
      historyCtrl.allRecords.insert(
        0,
        domain_reading.ReadingRecord(
          id: 'temp-${recordedAt.millisecondsSinceEpoch}',
          meterId: meterNumberDisplay,
          currentReading: currentValue,
          readingDate: recordedAt,
          billingCycle: cycle,
          previousReading: prevVal,
          previousReadingDate: prevDate,
          consumptionDifference: consumption,
          estimatedBillCostEgp: estimatedCost,
          tariffTier: tier,
          inputMethod: domainMethod,
          comparisonNote: notes,
        ),
      );
    }

    try {
      final db = Get.find<AppDatabase>();
      final repo = FloorReadingHistoryRepository(db);
      await repo.saveNewReading(
        currentReading: currentValue,
        previousReading: prevVal,
        recordedAt: recordedAt,
        previousReadingDate: prevDate,
        inputMethod: domainMethod,
        estimatedBillCostEgp: estimatedCost,
        tariffTier: tier,
        daysElapsed: daysElapsed,
        isBaseline: isBaseline,
        consumptionDifferenceOverride: consumption,
        notes: notes,
      );
      if (Get.isRegistered<AnalyticsController>()) {
        unawaited(Get.find<AnalyticsController>().loadDashboardData());
      }
      if (Get.isRegistered<BudgetManagementController>()) {
        unawaited(Get.find<BudgetManagementController>().loadBudget());
      }
      if (Get.isRegistered<BillBreakdownController>()) {
        unawaited(Get.find<BillBreakdownController>().loadLiveBill());
      }
      return true;
    } catch (_) {
      if (!isClosed) {
        previousReadingValue.value = isBaseline ? 0.0 : prevVal;
        previousReadingDate.value = prevDate;
        isNextReadingBaseline.value = isBaseline;
        cycleKwhBefore.value = prevCycleKwh;
      }
      if (historyCtrl != null && prevHistory != null) {
        historyCtrl.allRecords.assignAll(prevHistory);
      }
      return false;
    } finally {
      _isSaving = false;
    }
  }

  int _tierForKwh(double kwh) {
    if (kwh <= 50) return 1;
    if (kwh <= 100) return 2;
    if (kwh <= 200) return 3;
    if (kwh <= 350) return 4;
    if (kwh <= 650) return 5;
    if (kwh <= 1000) return 6;
    return 7;
  }

  @override
  void onClose() {
    _ocrService.dispose();
    super.onClose();
  }
}
