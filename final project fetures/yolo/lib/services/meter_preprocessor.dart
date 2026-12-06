import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:opencv_dart/opencv_dart.dart' as cv;

/// Container for the preprocessed tensor data and geometric mapping metadata.
class PreprocessedData {
  /// Flattened normalized RGB values: shape [1, 320, 320, 3], range [0.0, 1.0]
  final Float32List tensorBuffer;

  /// Letterbox scaling factor (gain = min(320 / origW, 320 / origH))
  final double gain;

  /// Horizontal letterbox padding in pixels
  final double padX;

  /// Vertical letterbox padding in pixels
  final double padY;

  /// Original cropped ROI dimensions
  final int originalWidth;
  final int originalHeight;

  /// Optional JPEG bytes of the CLAHE-enhanced image for visualization
  final Uint8List? processedImageBytes;

  const PreprocessedData({
    required this.tensorBuffer,
    required this.gain,
    required this.padX,
    required this.padY,
    required this.originalWidth,
    required this.originalHeight,
    this.processedImageBytes,
  });

  /// Maps a normalized bounding box (cx, cy, w, h) from letterboxed 320x320
  /// back to the original ROI image coordinate space.
  List<double> mapBoxToOriginal({
    required double normCx,
    required double normCy,
    required double normW,
    required double normH,
    int tensorSize = 320,
  }) {
    // 1. Pixel coords on 320x320 letterbox canvas
    final boxCx320 = normCx * tensorSize;
    final boxCy320 = normCy * tensorSize;
    final boxW320 = normW * tensorSize;
    final boxH320 = normH * tensorSize;

    // 2. Subtract padding
    final unpadCx = boxCx320 - padX;
    final unpadCy = boxCy320 - padY;

    // 3. Scale back by 1 / gain
    final origCx = unpadCx / gain;
    final origCy = unpadCy / gain;
    final origW = boxW320 / gain;
    final origH = boxH320 / gain;

    return [origCx, origCy, origW, origH];
  }

  /// Converts the interleaved HWC [R, G, B, R, G, B...] buffer into planar NCHW [RRR..., GGG..., BBB...] format.
  Float32List toNchw() {
    final totalPixels = tensorBuffer.length ~/ 3;
    final nchw = Float32List(tensorBuffer.length);
    for (int i = 0; i < totalPixels; i++) {
      final src = i * 3;
      nchw[i] = tensorBuffer[src];
      nchw[totalPixels + i] = tensorBuffer[src + 1];
      nchw[2 * totalPixels + i] = tensorBuffer[src + 2];
    }
    return nchw;
  }
}

/// Request parameters sent to the background isolate.
class _PreprocessRequest {
  final Uint8List rawImageBytes;
  final int targetSize;
  final double claheClipLimit;
  final int claheGridSize;

  _PreprocessRequest({
    required this.rawImageBytes,
    this.targetSize = 320,
    this.claheClipLimit = 2.0,
    this.claheGridSize = 8,
  });
}

/// Lightweight OpenCV preprocessing service for Egyptian mechanical meter readings.
class MeterPreprocessor {
  /// Runs CLAHE and letterboxing off the main UI thread via Flutter's compute().
  static Future<PreprocessedData> preprocess({
    required Uint8List rawImageBytes,
    int targetSize = 320,
    double claheClipLimit = 2.0,
    int claheGridSize = 8,
  }) async {
    return compute(
      _isolatePreprocess,
      _PreprocessRequest(
        rawImageBytes: rawImageBytes,
        targetSize: targetSize,
        claheClipLimit: claheClipLimit,
        claheGridSize: claheGridSize,
      ),
    );
  }

  /// Background Isolate worker function.
  static PreprocessedData _isolatePreprocess(_PreprocessRequest req) {
    try {
      return _preprocessWithOpenCV(req);
    } catch (e) {
      debugPrint('[MeterPreprocessor] OpenCV failed, using pure-Dart fallback: $e');
      return _preprocessWithDartFallback(req);
    }
  }

  /// High-performance OpenCV implementation:
  /// 1. Converts BGR to LAB color space.
  /// 2. Applies subtle CLAHE (clipLimit: 2.0, tileGridSize: 8x8) strictly to L channel
  ///    (preserving red vs. black drum color contrast).
  /// 3. Converts back to RGB and letterboxes to 320x320.
  static PreprocessedData _preprocessWithOpenCV(_PreprocessRequest req) {
    // 1. Decode bytes into OpenCV Mat (BGR)
    final mat = cv.imdecode(req.rawImageBytes, cv.IMREAD_COLOR);
    final origW = mat.cols;
    final origH = mat.rows;

    // 2. Convert BGR to LAB
    final labMat = cv.cvtColor(mat, cv.COLOR_BGR2Lab);

    // 3. Split LAB channels
    final channels = cv.split(labMat);
    final lChannel = channels[0];
    final aChannel = channels[1];
    final bChannel = channels[2];

    // 4. Apply CLAHE on L channel only
    final clahe = cv.createCLAHE(
      clipLimit: req.claheClipLimit,
      tileGridSize: (req.claheGridSize, req.claheGridSize),
    );
    final lClahe = clahe.apply(lChannel);

    // 5. Merge channels back
    final mergedVec = cv.VecMat.fromList([lClahe, aChannel, bChannel]);
    final enhancedLab = cv.merge(mergedVec);
    final enhancedRgb = cv.cvtColor(enhancedLab, cv.COLOR_Lab2RGB);

    // Clean up temporary Mats
    clahe.dispose();
    lChannel.dispose();
    aChannel.dispose();
    bChannel.dispose();
    lClahe.dispose();
    labMat.dispose();
    enhancedLab.dispose();

    // 6. Letterbox Resize to targetSize x targetSize (320x320)
    final target = req.targetSize;
    final gain = (target / origW < target / origH) ? (target / origW) : (target / origH);
    final newW = (origW * gain).round().clamp(1, target);
    final newH = (origH * gain).round().clamp(1, target);
    final padX = (target - newW) / 2.0;
    final padY = (target - newH) / 2.0;

    final resizedRgb = cv.resize(enhancedRgb, (newW, newH));

    // Construct 320x320 canvas with letterbox border
    final canvasMat = cv.copyMakeBorder(
      resizedRgb,
      padY.round(),
      (target - newH - padY.round()).clamp(0, target),
      padX.round(),
      (target - newW - padX.round()).clamp(0, target),
      cv.BORDER_CONSTANT,
      value: cv.Scalar.black,
    );

    // 7. Extract normalized Float32List tensor: shape [1, 320, 320, 3]
    final canvasBytes = canvasMat.data;
    final tensorBuffer = Float32List(target * target * 3);
    final totalPixels = target * target;

    for (int i = 0; i < totalPixels; i++) {
      final srcOffset = i * 3;
      tensorBuffer[srcOffset] = canvasBytes[srcOffset] / 255.0;         // R
      tensorBuffer[srcOffset + 1] = canvasBytes[srcOffset + 1] / 255.0; // G
      tensorBuffer[srcOffset + 2] = canvasBytes[srcOffset + 2] / 255.0; // B
    }

    // Optional preview JPEG
    final (_, previewBytes) = cv.imencode('.jpg', enhancedRgb);

    // Clean up
    mat.dispose();
    enhancedRgb.dispose();
    resizedRgb.dispose();
    canvasMat.dispose();

    return PreprocessedData(
      tensorBuffer: tensorBuffer,
      gain: gain,
      padX: padX,
      padY: padY,
      originalWidth: origW,
      originalHeight: origH,
      processedImageBytes: previewBytes,
    );
  }

  /// Pure-Dart fallback implementation using package:image:
  /// Used if OpenCV native binaries are not loaded on desktop or mock testing.
  static PreprocessedData _preprocessWithDartFallback(_PreprocessRequest req) {
    final decoded = img.decodeImage(req.rawImageBytes);
    if (decoded == null) {
      throw Exception('Failed to decode image bytes in fallback preprocessor');
    }

    final origW = decoded.width;
    final origH = decoded.height;
    final target = req.targetSize;

    // Contrast adjustment
    final contrastImg = img.adjustColor(decoded, contrast: 1.15, brightness: 1.05);

    // Compute letterbox dimensions
    final gain = (target / origW < target / origH) ? (target / origW) : (target / origH);
    final newW = (origW * gain).round().clamp(1, target);
    final newH = (origH * gain).round().clamp(1, target);
    final padX = (target - newW) / 2.0;
    final padY = (target - newH) / 2.0;

    final resized = img.copyResize(contrastImg, width: newW, height: newH);
    final canvas = img.Image(width: target, height: target);
    img.fill(canvas, color: img.ColorRgb8(0, 0, 0));
    img.compositeImage(canvas, resized, dstX: padX.round(), dstY: padY.round());

    // Float32 tensor
    final tensorBuffer = Float32List(target * target * 3);
    int idx = 0;
    for (int y = 0; y < target; y++) {
      for (int x = 0; x < target; x++) {
        final pixel = canvas.getPixel(x, y);
        tensorBuffer[idx++] = pixel.r / 255.0;
        tensorBuffer[idx++] = pixel.g / 255.0;
        tensorBuffer[idx++] = pixel.b / 255.0;
      }
    }

    final previewBytes = Uint8List.fromList(img.encodeJpg(contrastImg));

    return PreprocessedData(
      tensorBuffer: tensorBuffer,
      gain: gain,
      padX: padX,
      padY: padY,
      originalWidth: origW,
      originalHeight: origH,
      processedImageBytes: previewBytes,
    );
  }
}
