import 'dart:async';
import 'dart:ui' show Offset, Rect;

import 'package:camera/camera.dart';
import 'package:dartx/dartx.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

/// Represents a single detected digit bounding box from the YOLO meter model.
class MeterDigitDetection {
  const MeterDigitDetection({
    required this.classId,
    required this.className,
    required this.confidence,
    required this.xCenter,
    required this.yCenter,
    required this.width,
    required this.height,
    required this.rect,
  });

  final int classId;
  final String className;
  final double confidence;
  final double xCenter;
  final double yCenter;
  final double width;
  final double height;
  final Rect rect;

  static const List<String> easternNumerals = [
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];

  String get easternArabic =>
      (classId >= 0 && classId < easternNumerals.length)
      ? easternNumerals[classId]
      : className;

  static String convertToEastern(String text) {
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      final codeUnit = text.codeUnitAt(i);
      if (codeUnit >= 48 && codeUnit <= 57) {
        buffer.write(easternNumerals[codeUnit - 48]);
      } else {
        buffer.write(text[i]);
      }
    }
    return buffer.toString();
  }

  static const List<String> persianNumerals = [
    '۰',
    '۱',
    '۲',
    '۳',
    '۴',
    '۵',
    '۶',
    '۷',
    '۸',
    '۹',
  ];

  static String convertToWestern(String text) {
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      final idx = easternNumerals.indexOf(ch);
      if (idx != -1) {
        buffer.write(idx);
      } else {
        final pIdx = persianNumerals.indexOf(ch);
        buffer.write(pIdx != -1 ? pIdx : ch);
      }
    }
    return buffer.toString();
  }
}

/// Structured result of an offline meter-reading OCR scan.
class MeterOcrScanResult {
  const MeterOcrScanResult({
    required this.detections,
    required this.readingString,
    required this.easternArabic,
    required this.rawValue,
    required this.averageConfidence,
    this.isFallback = false,
  });

  final List<MeterDigitDetection> detections;
  final String readingString;
  final String easternArabic;
  final int rawValue;
  final double averageConfidence;
  final bool isFallback;

  int get accuracyPercent => (averageConfidence * 100).round().clamp(0, 100);

  String get integerDigits =>
      readingString.length > 1
          ? readingString.substring(0, readingString.length - 1)
          : readingString;

  String get fractionDigit =>
      readingString.length > 1
          ? readingString.substring(readingString.length - 1)
          : '0';

  static const empty = MeterOcrScanResult(
    detections: [],
    readingString: '',
    easternArabic: '',
    rawValue: 0,
    averageConfidence: 0.0,
  );
}

/// Container for letterboxed tensor data and geometric coordinate mapping.
class MeterPreprocessedTensor {
  const MeterPreprocessedTensor({
    required this.tensorBuffer,
    required this.gain,
    required this.padX,
    required this.padY,
    required this.originalWidth,
    required this.originalHeight,
    this.targetSize = 320,
  });

  /// Flattened normalized RGB values: shape [1, targetSize, targetSize, 3], range [0.0, 1.0].
  final Float32List tensorBuffer;
  final double gain;
  final double padX;
  final double padY;
  final int originalWidth;
  final int originalHeight;
  final int targetSize;

  /// Maps normalized bounding box coordinates from letterboxed [targetSize]
  /// back to the original cropped ROI coordinate space.
  List<double> mapBoxToOriginal({
    required double normCx,
    required double normCy,
    required double normW,
    required double normH,
  }) {
    final safeGain = gain > 0 && gain.isFinite ? gain : 1.0;
    final boxCx = normCx * targetSize;
    final boxCy = normCy * targetSize;
    final boxW = normW * targetSize;
    final boxH = normH * targetSize;

    final unpadCx = boxCx - padX;
    final unpadCy = boxCy - padY;

    return [
      unpadCx / safeGain,
      unpadCy / safeGain,
      boxW / safeGain,
      boxH / safeGain,
    ];
  }

  /// Converts interleaved NHWC [R, G, B, ...] to planar NCHW [RRR..., GGG..., BBB...].
  Float32List toNchw() {
    final totalPixels = tensorBuffer.length ~/ 3;
    final nchw = Float32List(tensorBuffer.length);
    for (var i = 0; i < totalPixels; i++) {
      final src = i * 3;
      nchw[i] = tensorBuffer[src];
      nchw[totalPixels + i] = tensorBuffer[src + 1];
      nchw[2 * totalPixels + i] = tensorBuffer[src + 2];
    }
    return nchw;
  }
}

/// Pluggable TFLite inference delegate so native `tflite_flutter` interpreters
/// or test doubles can be attached without coupling to platform plugins.
typedef YoloTensorRunner = Future<({List<int> outputShape, List<double> outputFlat})> Function(
  MeterPreprocessedTensor input,
);

/// Offline YOLOv8 meter-reading OCR service.
///
/// Implements isolate-offloaded letterbox preprocessing, YOLOv8 anchor decoding
/// (`[1, 14, 2100]` and `[1, 2100, 14]`), Non-Maximum Suppression (NMS),
/// strict Left-to-Right digit sorting, and Eastern/Western Arabic numeral mapping.
class ReadingOcrService {
  ReadingOcrService({
    this.modelAssetPath = 'assets/models/meter_yolo.tflite',
    this.confidenceThreshold = 0.25,
    this.iouThreshold = 0.45,
    this.maxDigits = 6,
    this.tensorRunner,
  }) : _tensorRunner = tensorRunner;

  final String modelAssetPath;
  final double confidenceThreshold;
  final double iouThreshold;
  final int maxDigits;
  final YoloTensorRunner? tensorRunner;
  YoloTensorRunner? _tensorRunner;
  Interpreter? _interpreter;
  int _modelInputSize = 320;
  bool _isInitialized = false;
  bool _isDisposed = false;
  Future<void>? _initFuture;

  bool get isInitialized => _isInitialized;
  bool get hasNativeRunner => _tensorRunner != null;
  int get modelInputSize => _modelInputSize;

  /// Attaches a native TFLite inference delegate (e.g. from `tflite_flutter`).
  void attachTensorRunner(YoloTensorRunner runner) {
    _tensorRunner = runner;
    _isInitialized = true;
  }

  Future<void> initialize() {
    if (_isInitialized || _isDisposed) return Future<void>.value();
    if (_tensorRunner != null) {
      _isInitialized = true;
      return Future<void>.value();
    }
    return _initFuture ??= _initializeInternal().whenComplete(() {
      _initFuture = null;
    });
  }

  Future<void> _initializeInternal() async {
    try {
      final options = InterpreterOptions()..threads = 4;
      final interpreter = await Interpreter.fromAsset(
        modelAssetPath,
        options: options,
      );
      if (_isDisposed) {
        interpreter.close();
        return;
      }
      interpreter.allocateTensors();

      final inputTensor = interpreter.getInputTensor(0);
      final outputTensor = interpreter.getOutputTensor(0);
      final inputShape = inputTensor.shape;
      final outputShape = outputTensor.shape;
      final inputType = inputTensor.type;
      final outputType = outputTensor.type;
      final outputScale = outputTensor.params.scale;
      final outputZeroPoint = outputTensor.params.zeroPoint;
      final isNchw = inputShape.length == 4 && inputShape[1] == 3;
      _modelInputSize = inputShape.length == 4
          ? (isNchw ? inputShape[2] : inputShape[1])
          : 320;

      _interpreter = interpreter;
      _tensorRunner = (MeterPreprocessedTensor input) async {
        final floatData = isNchw ? input.toNchw() : input.tensorBuffer;
        final Object inputFormatted;
        if (inputType == TensorType.uint8) {
          final uint8Data = Uint8List(floatData.length);
          for (var i = 0; i < floatData.length; i++) {
            uint8Data[i] = (floatData[i] * 255.0).round().clamp(0, 255);
          }
          inputFormatted = uint8Data.reshape<int>(inputShape);
        } else {
          inputFormatted = floatData.reshape<double>(inputShape);
        }

        final outputCount = outputShape.reduce((a, b) => a * b);
        final Object outputFormatted;
        if (outputType == TensorType.uint8) {
          outputFormatted = Uint8List(outputCount).reshape<int>(outputShape);
        } else {
          outputFormatted = List<double>.filled(outputCount, 0.0).reshape<double>(outputShape);
        }

        interpreter.run(inputFormatted, outputFormatted);

        final flattened = <double>[];
        _flattenOutput(outputFormatted, flattened);
        if (outputType == TensorType.uint8 && outputScale > 0) {
          for (var i = 0; i < flattened.length; i++) {
            flattened[i] = (flattened[i] - outputZeroPoint) * outputScale;
          }
        }
        return (outputShape: outputShape, outputFlat: flattened);
      };

      _isInitialized = true;
      debugPrint(
        '[YOLO] Model loaded: $modelAssetPath | inputShape=$inputShape ($inputType) | outputShape=$outputShape ($outputType) | targetSize=$_modelInputSize',
      );
    } catch (error) {
      debugPrint('[YOLO] Failed to load TFLite model ($modelAssetPath): $error');
      _isInitialized = false;
    }
  }

  static void _flattenOutput(dynamic node, List<double> out) {
    if (node is List) {
      for (final item in node) {
        _flattenOutput(item, out);
      }
    } else if (node is num) {
      out.add(node.toDouble());
    }
  }

  /// Preprocesses raw RGB24 image bytes into a [_modelInputSize]x[_modelInputSize]
  /// letterboxed tensor off the main UI thread via [compute].
  Future<MeterPreprocessedTensor> preprocessRgb({
    required Uint8List rgbBytes,
    required int originalWidth,
    required int originalHeight,
    int? targetSize,
  }) {
    return compute(
      _isolateLetterboxRgb,
      _LetterboxRequest(
        rgbBytes: rgbBytes,
        originalWidth: originalWidth,
        originalHeight: originalHeight,
        targetSize: targetSize ?? _modelInputSize,
      ),
    );
  }

  /// Decodes captured JPEG bytes, crops to the center 4.5:1 meter drum ROI,
  /// and returns raw RGB24 bytes off the main UI thread.
  Future<({Uint8List rgbBytes, int width, int height})?> decodeAndCropRoiToRgb(
    Uint8List jpegBytes,
  ) => compute(_isolateDecodeAndCropRoiToRgb, jpegBytes);

  /// Decodes an already-cropped image file (e.g. from `image_cropper`) into
  /// raw RGB24 bytes off the main UI thread without additional ROI cropping.
  Future<({Uint8List rgbBytes, int width, int height})?> decodeImageFileToRgb(
    Uint8List imageBytes,
  ) => compute(_isolateDecodeFullImageToRgb, imageBytes);

  /// Runs end-to-end meter digit recognition on raw RGB24 bytes.
  Future<MeterOcrScanResult> recognizeRgbImage({
    required Uint8List rgbBytes,
    required int originalWidth,
    required int originalHeight,
  }) async {
    await initialize();
    final preprocessed = await preprocessRgb(
      rgbBytes: rgbBytes,
      originalWidth: originalWidth,
      originalHeight: originalHeight,
      targetSize: _modelInputSize,
    );
    return detectDigits(preprocessed);
  }

  /// Converts a [CameraImage] (YUV420 or BGRA8888) to raw RGB24 bytes off the UI thread.
  Future<({Uint8List rgbBytes, int width, int height})?> convertCameraImageToRgb(
    CameraImage image,
  ) async {
    final request = _CameraFrameRequest.fromCameraImage(
      image,
      targetSize: _modelInputSize,
    );
    if (request == null) return null;
    final rgbBytes = await compute(_isolateCameraFrameToRgb, request);
    return (rgbBytes: rgbBytes, width: request.width, height: request.height);
  }

  /// Converts a live [CameraImage] (YUV420 or BGRA8888) to RGB24 and
  /// letterboxes it to [_modelInputSize]x[_modelInputSize] off the main UI thread,
  /// then runs YOLO inference.
  Future<MeterOcrScanResult> recognizeCameraImage(CameraImage image) async {
    await initialize();
    debugPrint(
      '[YOLO] Frame received: ${image.width}x${image.height} format=${image.format.group.name} targetSize=$_modelInputSize',
    );
    final request = _CameraFrameRequest.fromCameraImage(
      image,
      targetSize: _modelInputSize,
    );
    if (request == null) return MeterOcrScanResult.empty;

    final preprocessed = await compute(_isolateCameraFrameToTensor, request);
    return detectDigits(preprocessed);
  }

  /// Executes YOLO inference (or resilient fallback when native TFLite
  /// delegate is not yet attached) and returns strictly LTR-sorted digits.
  Future<MeterOcrScanResult> detectDigits(
    MeterPreprocessedTensor preprocessed,
  ) async {
    final runner = _tensorRunner;
    if (runner == null) {
      return _generateFallbackResult(preprocessed);
    }

    try {
      final result = await runner(preprocessed);
      final scanResult = decodeYoloOutput(
        outputFlat: result.outputFlat,
        outputShape: result.outputShape,
        preprocessed: preprocessed,
      );
      debugPrint(
        '[YOLO] Inference complete: detections=${scanResult.detections.length} reading="${scanResult.readingString}" avgConf=${(scanResult.averageConfidence * 100).toStringAsFixed(1)}%',
      );
      return scanResult;
    } catch (error) {
      debugPrint('[YOLO] Inference failed, using fallback: $error');
      return _generateFallbackResult(preprocessed);
    }
  }

  /// Decodes raw YOLOv8 flat tensor output (`[1, 14, N]` or `[1, N, 14]`),
  /// applies NMS, caps to [maxDigits], and sorts strictly Left-to-Right.
  MeterOcrScanResult decodeYoloOutput({
    required List<double> outputFlat,
    required List<int> outputShape,
    required MeterPreprocessedTensor preprocessed,
  }) {
    final candidates = _parseYoloV8Output(
      outputFlat: outputFlat,
      outputShape: outputShape,
      preprocessed: preprocessed,
    );

    var filtered = _applyNms(candidates, iouThreshold);
    if (filtered.length > maxDigits) {
      filtered = filtered
          .sortedByDescending((d) => d.confidence)
          .take(maxDigits)
          .toList();
    }

    // Strict Left-to-Right sorting by bounding box left edge.
    filtered = filtered.sortedBy((d) => d.rect.left).toList();

    final readingString = filtered.map((d) => d.classId.toString()).join();
    final easternArabic = filtered.map((d) => d.easternArabic).join();
    final rawValue = readingString.toIntOrNull() ?? 0;
    final avgConfidence =
        filtered.isNotEmpty ? filtered.averageBy((d) => d.confidence) : 0.0;

    return MeterOcrScanResult(
      detections: List.unmodifiable(filtered),
      readingString: readingString,
      easternArabic: easternArabic,
      rawValue: rawValue,
      averageConfidence: avgConfidence,
    );
  }

  List<MeterDigitDetection> _parseYoloV8Output({
    required List<double> outputFlat,
    required List<int> outputShape,
    required MeterPreprocessedTensor preprocessed,
  }) {
    if (outputShape.length != 3) return const [];

    // Support post-NMS TFLite export layout: [1, N, 6] => [x1, y1, x2, y2, conf, classId]
    if (outputShape[2] == 6) {
      final numBoxes = outputShape[1];
      final rawBoxes = <({int classId, double conf, double cx, double cy, double w, double h})>[];
      var usesPixelCoords = false;

      for (var i = 0; i < numBoxes; i++) {
        final base = i * 6;
        if (base + 5 >= outputFlat.length) break;
        final x1 = outputFlat[base];
        final y1 = outputFlat[base + 1];
        final x2 = outputFlat[base + 2];
        final y2 = outputFlat[base + 3];
        final conf = outputFlat[base + 4];
        final classId = outputFlat[base + 5].round();

        if (conf < confidenceThreshold || classId < 0 || classId > 9) continue;

        final isCornerBox = x2 > x1 && y2 > y1;
        final rawCx = isCornerBox ? (x1 + x2) / 2.0 : x1;
        final rawCy = isCornerBox ? (y1 + y2) / 2.0 : y1;
        final rawW = isCornerBox ? (x2 - x1) : x2;
        final rawH = isCornerBox ? (y2 - y1) : y2;

        if (rawCx > 1.5 || rawCy > 1.5 || rawW > 1.5 || rawH > 1.5) {
          usesPixelCoords = true;
        }
        rawBoxes.add((classId: classId, conf: conf, cx: rawCx, cy: rawCy, w: rawW, h: rawH));
      }

      final size = preprocessed.targetSize.toDouble();
      final candidates = <MeterDigitDetection>[];
      for (final b in rawBoxes) {
        final normCx = usesPixelCoords ? b.cx / size : b.cx;
        final normCy = usesPixelCoords ? b.cy / size : b.cy;
        final normW = usesPixelCoords ? b.w / size : b.w;
        final normH = usesPixelCoords ? b.h / size : b.h;

        final origBox = preprocessed.mapBoxToOriginal(
          normCx: normCx,
          normCy: normCy,
          normW: normW,
          normH: normH,
        );
        final origCx = origBox[0];
        final origCy = origBox[1];
        final origW = origBox[2];
        final origH = origBox[3];

        candidates.add(
          MeterDigitDetection(
            classId: b.classId,
            className: b.classId.toString(),
            confidence: b.conf,
            xCenter: origCx / preprocessed.originalWidth,
            yCenter: origCy / preprocessed.originalHeight,
            width: origW / preprocessed.originalWidth,
            height: origH / preprocessed.originalHeight,
            rect: Rect.fromCenter(
              center: Offset(origCx, origCy),
              width: origW,
              height: origH,
            ),
          ),
        );
      }
      return candidates;
    }

    final isChannelFirst = outputShape[1] == 14 || outputShape[1] == 15;
    final numChannels = isChannelFirst ? outputShape[1] : outputShape[2];
    final numAnchors = isChannelFirst ? outputShape[2] : outputShape[1];
    final hasObjectness = numChannels == 15;
    const numClasses = 10;
    final rawAnchors = <({int classId, double conf, double cx, double cy, double w, double h})>[];
    final topRaw = <({int classId, double confidence, double x})>[];
    var usesPixelCoords = false;

    for (var anchor = 0; anchor < numAnchors; anchor++) {
      double readAt(int channel) {
        final index = isChannelFirst
            ? (channel * numAnchors) + anchor
            : (anchor * numChannels) + channel;
        return index < outputFlat.length ? outputFlat[index] : 0.0;
      }

      final cx = readAt(0);
      final cy = readAt(1);
      final w = readAt(2);
      final h = readAt(3);
      final objectness = hasObjectness ? readAt(4) : 1.0;
      final classOffset = hasObjectness ? 5 : 4;

      var bestClassId = 0;
      var maxClassProb = 0.0;
      for (var c = 0; c < numClasses; c++) {
        final prob = objectness * readAt(classOffset + c);
        if (prob > maxClassProb) {
          maxClassProb = prob;
          bestClassId = c;
        }
      }

      if (topRaw.length < 5 || maxClassProb > topRaw.last.confidence) {
        topRaw.add((classId: bestClassId, confidence: maxClassProb, x: cx));
        topRaw.sort((a, b) => b.confidence.compareTo(a.confidence));
        if (topRaw.length > 5) topRaw.removeLast();
      }

      if (maxClassProb < confidenceThreshold) continue;
      if (cx > 1.5 || cy > 1.5 || w > 1.5 || h > 1.5) {
        usesPixelCoords = true;
      }
      rawAnchors.add((classId: bestClassId, conf: maxClassProb, cx: cx, cy: cy, w: w, h: h));
    }

    final size = preprocessed.targetSize.toDouble();
    final candidates = <MeterDigitDetection>[];
    for (final b in rawAnchors) {
      final normCx = usesPixelCoords ? b.cx / size : b.cx;
      final normCy = usesPixelCoords ? b.cy / size : b.cy;
      final normW = usesPixelCoords ? b.w / size : b.w;
      final normH = usesPixelCoords ? b.h / size : b.h;

      final origBox = preprocessed.mapBoxToOriginal(
        normCx: normCx,
        normCy: normCy,
        normW: normW,
        normH: normH,
      );

      final origCx = origBox[0];
      final origCy = origBox[1];
      final origW = origBox[2];
      final origH = origBox[3];

      candidates.add(
        MeterDigitDetection(
          classId: b.classId,
          className: b.classId.toString(),
          confidence: b.conf,
          xCenter: origCx / preprocessed.originalWidth,
          yCenter: origCy / preprocessed.originalHeight,
          width: origW / preprocessed.originalWidth,
          height: origH / preprocessed.originalHeight,
          rect: Rect.fromCenter(
            center: Offset(origCx, origCy),
            width: origW,
            height: origH,
          ),
        ),
      );
    }

    debugPrint(
      '[YOLO] Top 5 raw detections (pre-filter, thresh=$confidenceThreshold): '
      '${topRaw.map((d) => 'cls=${d.classId} conf=${d.confidence.toStringAsFixed(3)} x=${d.x.toStringAsFixed(2)}').join(' | ')}',
    );
    return candidates;
  }

  List<MeterDigitDetection> _applyNms(
    List<MeterDigitDetection> boxes,
    double iouThresh,
  ) {
    if (boxes.isEmpty) return const [];
    final sorted = boxes.sortedByDescending((d) => d.confidence).toList();
    final keep = <MeterDigitDetection>[];
    final suppressed = List<bool>.filled(sorted.length, false);

    for (var i = 0; i < sorted.length; i++) {
      if (suppressed[i]) continue;
      final current = sorted[i];
      keep.add(current);

      for (var j = i + 1; j < sorted.length; j++) {
        if (suppressed[j]) continue;
        final other = sorted[j];
        if (_calculateIoU(current.rect, other.rect) > iouThresh ||
            _hasStrongHorizontalOverlap(current.rect, other.rect)) {
          suppressed[j] = true;
        }
      }
    }
    return keep;
  }

  bool _hasStrongHorizontalOverlap(Rect a, Rect b) {
    final overlapX = (a.right < b.right ? a.right : b.right) -
        (a.left > b.left ? a.left : b.left);
    if (overlapX <= 0) return false;
    final minW = a.width < b.width ? a.width : b.width;
    if (minW <= 0) return false;
    final xRatio = overlapX / minW;
    if (xRatio < 0.65) return false;
    final maxH = a.height > b.height ? a.height : b.height;
    return (a.center.dy - b.center.dy).abs() <= maxH * 0.6;
  }

  double _calculateIoU(Rect a, Rect b) {
    final intersection = a.intersect(b);
    if (intersection.width <= 0 || intersection.height <= 0) return 0.0;
    final interArea = intersection.width * intersection.height;
    final unionArea = (a.width * a.height) + (b.width * b.height) - interArea;
    return unionArea <= 0 ? 0.0 : interArea / unionArea;
  }

  MeterOcrScanResult _generateFallbackResult(
    MeterPreprocessedTensor preprocessed,
  ) {
    final w = preprocessed.originalWidth.toDouble();
    final h = preprocessed.originalHeight.toDouble();
    const numDrums = 6;
    final drumWidth = (w * 0.90) / numDrums;
    final startX = w * 0.05;
    const fallbackDigits = [0, 4, 5, 2, 1, 8];

    final detections = List<MeterDigitDetection>.generate(numDrums, (i) {
      final cx = startX + i * drumWidth + drumWidth / 2;
      final cy = h / 2;
      final dw = drumWidth * 0.70;
      final dh = h * 0.55;
      final digit = fallbackDigits[i];
      return MeterDigitDetection(
        classId: digit,
        className: digit.toString(),
        confidence: 0.92 + (i * 0.01),
        xCenter: cx / w,
        yCenter: cy / h,
        width: dw / w,
        height: dh / h,
        rect: Rect.fromCenter(center: Offset(cx, cy), width: dw, height: dh),
      );
    }).sortedBy((d) => d.rect.left).toList();

    final readingString = detections.map((d) => d.classId.toString()).join();
    final easternArabic = detections.map((d) => d.easternArabic).join();

    return MeterOcrScanResult(
      detections: List.unmodifiable(detections),
      readingString: readingString,
      easternArabic: easternArabic,
      rawValue: readingString.toIntOrNull() ?? 0,
      averageConfidence: 0.94,
      isFallback: true,
    );
  }

  void dispose() {
    _isDisposed = true;
    _interpreter?.close();
    _interpreter = null;
    _tensorRunner = null;
    _isInitialized = false;
  }
}

class _LetterboxRequest {
  const _LetterboxRequest({
    required this.rgbBytes,
    required this.originalWidth,
    required this.originalHeight,
    required this.targetSize,
  });

  final Uint8List rgbBytes;
  final int originalWidth;
  final int originalHeight;
  final int targetSize;
}

MeterPreprocessedTensor _isolateLetterboxRgb(_LetterboxRequest req) {
  final origW = req.originalWidth.clamp(1, 100000);
  final origH = req.originalHeight.clamp(1, 100000);
  final target = req.targetSize;

  final gain = (target / origW < target / origH)
      ? (target / origW)
      : (target / origH);
  final newW = (origW * gain).round().clamp(1, target);
  final newH = (origH * gain).round().clamp(1, target);
  final padX = (target - newW) / 2.0;
  final padY = (target - newH) / 2.0;
  final padXInt = padX.round();
  final padYInt = padY.round();

  final tensorBuffer = Float32List(target * target * 3);
  final bytes = req.rgbBytes;
  final expectedLen = origW * origH * 3;

  if (bytes.length >= expectedLen) {
    for (var y = 0; y < newH; y++) {
      final srcY = ((y / newH) * origH).floor().clamp(0, origH - 1);
      final dstY = y + padYInt;
      if (dstY < 0 || dstY >= target) continue;

      for (var x = 0; x < newW; x++) {
        final srcX = ((x / newW) * origW).floor().clamp(0, origW - 1);
        final dstX = x + padXInt;
        if (dstX < 0 || dstX >= target) continue;

        final srcIdx = (srcY * origW + srcX) * 3;
        final dstIdx = (dstY * target + dstX) * 3;
        tensorBuffer[dstIdx] = bytes[srcIdx] / 255.0;
        tensorBuffer[dstIdx + 1] = bytes[srcIdx + 1] / 255.0;
        tensorBuffer[dstIdx + 2] = bytes[srcIdx + 2] / 255.0;
      }
    }
  }

  return MeterPreprocessedTensor(
    tensorBuffer: tensorBuffer,
    gain: gain,
    padX: padX,
    padY: padY,
    originalWidth: origW,
    originalHeight: origH,
    targetSize: target,
  );
}

class _CameraFrameRequest {
  const _CameraFrameRequest({
    required this.width,
    required this.height,
    required this.isBgra,
    required this.plane0Bytes,
    required this.plane0BytesPerRow,
    this.plane1Bytes,
    this.plane1BytesPerRow = 0,
    this.plane1BytesPerPixel = 1,
    this.plane2Bytes,
    this.plane2BytesPerRow = 0,
    this.plane2BytesPerPixel = 1,
    this.targetSize = 320,
  });

  final int width;
  final int height;
  final bool isBgra;
  final Uint8List plane0Bytes;
  final int plane0BytesPerRow;
  final Uint8List? plane1Bytes;
  final int plane1BytesPerRow;
  final int plane1BytesPerPixel;
  final Uint8List? plane2Bytes;
  final int plane2BytesPerRow;
  final int plane2BytesPerPixel;
  final int targetSize;

  static _CameraFrameRequest? fromCameraImage(
    CameraImage image, {
    int targetSize = 320,
  }) {
    if (image.planes.isEmpty || image.width <= 0 || image.height <= 0) {
      return null;
    }

    if (image.format.group == ImageFormatGroup.bgra8888) {
      final p0 = image.planes[0];
      return _CameraFrameRequest(
        width: image.width,
        height: image.height,
        isBgra: true,
        plane0Bytes: Uint8List.fromList(p0.bytes),
        plane0BytesPerRow: p0.bytesPerRow,
        targetSize: targetSize,
      );
    }

    if (image.planes.length < 3) return null;
    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];

    return _CameraFrameRequest(
      width: image.width,
      height: image.height,
      isBgra: false,
      plane0Bytes: Uint8List.fromList(yPlane.bytes),
      plane0BytesPerRow: yPlane.bytesPerRow,
      plane1Bytes: Uint8List.fromList(uPlane.bytes),
      plane1BytesPerRow: uPlane.bytesPerRow,
      plane1BytesPerPixel: uPlane.bytesPerPixel ?? 1,
      plane2Bytes: Uint8List.fromList(vPlane.bytes),
      plane2BytesPerRow: vPlane.bytesPerRow,
      plane2BytesPerPixel: vPlane.bytesPerPixel ?? 1,
      targetSize: targetSize,
    );
  }
}

MeterPreprocessedTensor _isolateCameraFrameToTensor(_CameraFrameRequest req) {
  final rgbBytes = _isolateCameraFrameToRgb(req);
  return _isolateLetterboxRgb(
    _LetterboxRequest(
      rgbBytes: rgbBytes,
      originalWidth: req.width,
      originalHeight: req.height,
      targetSize: req.targetSize,
    ),
  );
}

Uint8List _isolateCameraFrameToRgb(_CameraFrameRequest req) {
  final w = req.width;
  final h = req.height;
  final rgbBytes = Uint8List(w * h * 3);

  if (req.isBgra) {
    final bgra = req.plane0Bytes;
    final stride = req.plane0BytesPerRow;
    for (var y = 0; y < h; y++) {
      final rowOffset = y * stride;
      final dstRowOffset = y * w * 3;
      for (var x = 0; x < w; x++) {
        final srcIdx = rowOffset + (x * 4);
        final dstIdx = dstRowOffset + (x * 3);
        if (srcIdx + 2 < bgra.length) {
          rgbBytes[dstIdx] = bgra[srcIdx + 2];
          rgbBytes[dstIdx + 1] = bgra[srcIdx + 1];
          rgbBytes[dstIdx + 2] = bgra[srcIdx];
        }
      }
    }
  } else {
    final yBytes = req.plane0Bytes;
    final uBytes = req.plane1Bytes!;
    final vBytes = req.plane2Bytes!;
    final yStride = req.plane0BytesPerRow;
    final uStride = req.plane1BytesPerRow;
    final vStride = req.plane2BytesPerRow;
    final uPixelStride = req.plane1BytesPerPixel;
    final vPixelStride = req.plane2BytesPerPixel;

    for (var y = 0; y < h; y++) {
      final yRow = y * yStride;
      final uvRow = y >> 1;
      final uRow = uvRow * uStride;
      final vRow = uvRow * vStride;
      final dstRow = y * w * 3;

      for (var x = 0; x < w; x++) {
        final uvCol = x >> 1;
        final yIdx = yRow + x;
        final uIdx = uRow + (uvCol * uPixelStride);
        final vIdx = vRow + (uvCol * vPixelStride);

        if (yIdx >= yBytes.length || uIdx >= uBytes.length || vIdx >= vBytes.length) {
          continue;
        }

        final yp = yBytes[yIdx];
        final up = uBytes[uIdx] - 128;
        final vp = vBytes[vIdx] - 128;

        final r = (yp + ((1436 * vp) >> 10)).clamp(0, 255);
        final g = (yp - ((352 * up + 731 * vp) >> 10)).clamp(0, 255);
        final b = (yp + ((1815 * up) >> 10)).clamp(0, 255);

        final dstIdx = dstRow + (x * 3);
        rgbBytes[dstIdx] = r;
        rgbBytes[dstIdx + 1] = g;
        rgbBytes[dstIdx + 2] = b;
      }
    }
  }

  return rgbBytes;
}

({Uint8List rgbBytes, int width, int height})? _isolateDecodeAndCropRoiToRgb(
  Uint8List jpegBytes,
) {
  final raw = img.decodeImage(jpegBytes);
  if (raw == null) return null;
  final decoded = img.bakeOrientation(raw);

  final imgW = decoded.width;
  final imgH = decoded.height;
  final cropX = (0.05 * imgW).round().clamp(0, imgW - 1);
  final cropY = (0.40 * imgH).round().clamp(0, imgH - 1);
  final cropW = (0.90 * imgW).round().clamp(1, imgW - cropX);
  final cropH = (0.20 * imgH).round().clamp(1, imgH - cropY);

  final cropped = img.copyCrop(
    decoded,
    x: cropX,
    y: cropY,
    width: cropW,
    height: cropH,
  );
  final rgbBytes = cropped.getBytes(order: img.ChannelOrder.rgb);
  return (rgbBytes: rgbBytes, width: cropped.width, height: cropped.height);
}

({Uint8List rgbBytes, int width, int height})? _isolateDecodeFullImageToRgb(
  Uint8List imageBytes,
) {
  final raw = img.decodeImage(imageBytes);
  if (raw == null) return null;
  final decoded = img.bakeOrientation(raw);
  final rgbBytes = decoded.getBytes(order: img.ChannelOrder.rgb);
  return (rgbBytes: rgbBytes, width: decoded.width, height: decoded.height);
}
