import 'dart:async';
import 'dart:isolate';

import 'package:camera/camera.dart';
import 'package:dartx/dartx.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import 'reading_ocr_service.dart';

/// Persistent background isolate worker that keeps `meter_yolo.tflite` loaded
/// in memory via [Interpreter.fromBuffer] and runs all pixel conversion,
/// letterboxing, inference, NMS, and LTR digit sorting off the Main UI isolate.
class YoloIsolateWorker {
  YoloIsolateWorker({
    this.modelAssetPath = 'assets/models/meter_yolo.tflite',
    this.confidenceThreshold = 0.25,
    this.iouThreshold = 0.45,
    this.maxDigits = 6,
  });

  final String modelAssetPath;
  final double confidenceThreshold;
  final double iouThreshold;
  final int maxDigits;

  Isolate? _isolate;
  ReceivePort? _receivePort;
  ReceivePort? _errorPort;
  ReceivePort? _exitPort;
  SendPort? _workerSendPort;
  StreamSubscription<dynamic>? _portSub;
  StreamSubscription<dynamic>? _errorSub;
  StreamSubscription<dynamic>? _exitSub;

  Completer<SendPort>? _handshakeCompleter;
  Completer<void>? _initCompleter;
  final Map<int, Completer<MeterOcrScanResult?>> _pending = {};
  int _nextRequestId = 1;

  bool _isInitialized = false;
  bool _isInitializing = false;
  bool _isWorkerBusy = false;
  bool _isDisposed = false;

  bool get isInitialized => _isInitialized;
  bool get isBusy => _isWorkerBusy;

  static const Duration _inferenceTimeout = Duration(seconds: 5);

  /// Loads `meter_yolo.tflite` bytes once on the main isolate and spawns one
  /// persistent worker isolate with `Interpreter.fromBuffer(modelBytes)`.
  Future<void> initialize() async {
    if (_isInitialized || _isInitializing || _isDisposed) return;
    _isInitializing = true;

    try {
      final byteData = await rootBundle.load(modelAssetPath);
      if (_isDisposed) return;

      final modelBytes = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );

      final receivePort = ReceivePort();
      final errorPort = ReceivePort();
      final exitPort = ReceivePort();
      _receivePort = receivePort;
      _errorPort = errorPort;
      _exitPort = exitPort;
      _initCompleter = Completer<void>();

      final handshake = Completer<SendPort>();
      _handshakeCompleter = handshake;
      _portSub = receivePort.listen((message) {
        if (message is SendPort) {
          if (!handshake.isCompleted) handshake.complete(message);
          return;
        }
        if (message is Map<String, dynamic>) {
          _handleWorkerMessage(message);
        }
      });

      _errorSub = errorPort.listen((err) {
        debugPrint('[YOLO-Isolate] Uncaught worker error: $err');
        _handleWorkerCrash();
      });
      _exitSub = exitPort.listen((_) {
        if (!_isDisposed && _isInitialized) {
          debugPrint('[YOLO-Isolate] Worker exited unexpectedly.');
          _handleWorkerCrash();
        }
      });

      _isolate = await Isolate.spawn(
        _yoloWorkerEntryPoint,
        receivePort.sendPort,
        onError: errorPort.sendPort,
        onExit: exitPort.sendPort,
        debugName: 'YoloWorkerIsolate',
      );
      if (_isDisposed) {
        _cleanupIsolateResources(graceful: false);
        return;
      }

      final workerPort = await handshake.future.timeout(_inferenceTimeout);
      if (_isDisposed) {
        _cleanupIsolateResources(graceful: false);
        return;
      }
      _workerSendPort = workerPort;

      workerPort.send({
        'type': 'init',
        'modelBytes': TransferableTypedData.fromList([modelBytes]),
        'confidenceThreshold': confidenceThreshold,
        'iouThreshold': iouThreshold,
        'maxDigits': maxDigits,
      });

      await _initCompleter!.future.timeout(const Duration(seconds: 15));
      if (_isDisposed) {
        _cleanupIsolateResources(graceful: false);
        return;
      }
      _isInitialized = true;
    } catch (error) {
      debugPrint('[YOLO-Isolate] Failed to initialize worker: $error');
      _isInitialized = false;
      _cleanupIsolateResources(graceful: false);
    } finally {
      _isInitializing = false;
    }
  }

  void _handleWorkerCrash() {
    _isInitialized = false;
    _isWorkerBusy = false;
    for (final completer in _pending.values) {
      if (!completer.isCompleted) completer.complete(null);
    }
    _pending.clear();
    if (!(_handshakeCompleter?.isCompleted ?? true)) {
      _handshakeCompleter?.completeError(StateError('Worker crashed'));
    }
    if (!(_initCompleter?.isCompleted ?? true)) {
      _initCompleter?.completeError(StateError('Worker crashed'));
    }
    _cleanupIsolateResources(graceful: false);
  }

  void _cleanupIsolateResources({required bool graceful}) {
    final isolate = _isolate;
    final sendPort = _workerSendPort;
    _workerSendPort = null;
    _isolate = null;

    if (graceful && sendPort != null) {
      try {
        sendPort.send({'type': 'dispose'});
      } catch (_) {}
    }

    unawaited(_portSub?.cancel());
    _portSub = null;
    unawaited(_errorSub?.cancel());
    _errorSub = null;
    unawaited(_exitSub?.cancel());
    _exitSub = null;

    _receivePort?.close();
    _receivePort = null;
    _errorPort?.close();
    _errorPort = null;
    _exitPort?.close();
    _exitPort = null;

    if (isolate != null) {
      if (graceful) {
        isolate.kill(priority: Isolate.beforeNextEvent);
        Timer(const Duration(milliseconds: 250), () {
          try {
            isolate.kill(priority: Isolate.immediate);
          } catch (_) {}
        });
      } else {
        isolate.kill(priority: Isolate.immediate);
      }
    }
  }

  void _handleWorkerMessage(Map<String, dynamic> message) {
    final type = message['type'] as String?;
    if (type == 'init_ok') {
      debugPrint(
        '[YOLO-Isolate] Worker ready | inputShape=${message['inputShape']} outputShape=${message['outputShape']} targetSize=${message['targetSize']}',
      );
      if (!(_initCompleter?.isCompleted ?? true)) {
        _initCompleter?.complete();
      }
      return;
    }
    if (type == 'init_error') {
      final err = message['error'] ?? 'Unknown init error';
      debugPrint('[YOLO-Isolate] Worker init error: $err');
      if (!(_initCompleter?.isCompleted ?? true)) {
        _initCompleter?.completeError(StateError('$err'));
      }
      return;
    }
    if (type == 'result') {
      final id = message['id'] as int?;
      if (id == null) return;
      final completer = _pending.remove(id);
      if (completer == null || completer.isCompleted) return;
      completer.complete(_decodeResultPayload(message));
    }
  }

  /// Sends raw JPEG bytes from `takePicture()` to the worker isolate.
  /// Drops the frame immediately (returns `null`) if the worker is busy.
  Future<MeterOcrScanResult?> inferJpegBytes(
    Uint8List jpegBytes, {
    bool cropRoi = true,
  }) async {
    if (!_isInitialized || _isDisposed || _isWorkerBusy) return null;
    final workerPort = _workerSendPort;
    if (workerPort == null) return null;

    _isWorkerBusy = true;
    final id = _nextRequestId++;
    final completer = Completer<MeterOcrScanResult?>();
    _pending[id] = completer;

    try {
      workerPort.send({
        'type': 'infer_jpeg',
        'id': id,
        'cropRoi': cropRoi,
        'bytes': TransferableTypedData.fromList([jpegBytes]),
      });
      return await completer.future.timeout(_inferenceTimeout);
    } catch (error) {
      _pending.remove(id);
      debugPrint('[YOLO-Isolate] JPEG inference error: $error');
      return null;
    } finally {
      _isWorkerBusy = false;
    }
  }

  /// Extracts raw [CameraImage] plane bytes with zero pixel loops on the main
  /// isolate and offloads YUV420/BGRA->RGB, resizing, and TFLite inference to
  /// the persistent worker isolate. Drops frames when busy.
  Future<MeterOcrScanResult?> inferCameraImage(CameraImage image) async {
    if (!_isInitialized || _isDisposed || _isWorkerBusy) return null;
    if (image.planes.isEmpty || image.width <= 0 || image.height <= 0) return null;
    final workerPort = _workerSendPort;
    if (workerPort == null) return null;

    _isWorkerBusy = true;
    final id = _nextRequestId++;
    final completer = Completer<MeterOcrScanResult?>();
    _pending[id] = completer;

    try {
      final isBgra = image.format.group == ImageFormatGroup.bgra8888;
      if (isBgra) {
        final p0 = image.planes[0];
        workerPort.send({
          'type': 'infer_yuv',
          'id': id,
          'width': image.width,
          'height': image.height,
          'isBgra': true,
          'p0': TransferableTypedData.fromList([p0.bytes]),
          'p0Stride': p0.bytesPerRow,
        });
      } else {
        if (image.planes.length < 3) {
          _pending.remove(id);
          return null;
        }
        final yP = image.planes[0];
        final uP = image.planes[1];
        final vP = image.planes[2];
        workerPort.send({
          'type': 'infer_yuv',
          'id': id,
          'width': image.width,
          'height': image.height,
          'isBgra': false,
          'p0': TransferableTypedData.fromList([yP.bytes]),
          'p0Stride': yP.bytesPerRow,
          'p1': TransferableTypedData.fromList([uP.bytes]),
          'p1Stride': uP.bytesPerRow,
          'p1PixelStride': uP.bytesPerPixel ?? 1,
          'p2': TransferableTypedData.fromList([vP.bytes]),
          'p2Stride': vP.bytesPerRow,
          'p2PixelStride': vP.bytesPerPixel ?? 1,
        });
      }
      return await completer.future.timeout(_inferenceTimeout);
    } catch (error) {
      _pending.remove(id);
      debugPrint('[YOLO-Isolate] CameraImage inference error: $error');
      return null;
    } finally {
      _isWorkerBusy = false;
    }
  }

  MeterOcrScanResult _decodeResultPayload(Map<String, dynamic> payload) {
    final rawList = (payload['detections'] as List<dynamic>? ?? const []);
    final detections = rawList.map((entry) {
      final m = entry as Map<String, dynamic>;
      return MeterDigitDetection(
        classId: m['classId'] as int,
        className: (m['classId'] as int).toString(),
        confidence: (m['confidence'] as num).toDouble(),
        xCenter: (m['xCenter'] as num).toDouble(),
        yCenter: (m['yCenter'] as num).toDouble(),
        width: (m['width'] as num).toDouble(),
        height: (m['height'] as num).toDouble(),
        rect: Rect.fromLTRB(
          (m['left'] as num).toDouble(),
          (m['top'] as num).toDouble(),
          (m['right'] as num).toDouble(),
          (m['bottom'] as num).toDouble(),
        ),
      );
    }).toList(growable: false);

    return MeterOcrScanResult(
      detections: List.unmodifiable(detections),
      readingString: payload['readingString'] as String? ?? '',
      easternArabic: payload['easternArabic'] as String? ?? '',
      rawValue: payload['rawValue'] as int? ?? 0,
      averageConfidence: (payload['averageConfidence'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Gracefully shuts down the worker isolate and closes all ports.
  void dispose() {
    _isDisposed = true;
    _isInitialized = false;
    _isWorkerBusy = false;

    for (final completer in _pending.values) {
      if (!completer.isCompleted) completer.complete(null);
    }
    _pending.clear();

    if (!(_handshakeCompleter?.isCompleted ?? true)) {
      _handshakeCompleter?.completeError(StateError('Worker disposed'));
    }
    if (!(_initCompleter?.isCompleted ?? true)) {
      _initCompleter?.completeError(StateError('Worker disposed'));
    }

    _cleanupIsolateResources(graceful: true);
  }
}

/// Dedicated persistent background isolate entry point.
void _yoloWorkerEntryPoint(SendPort mainSendPort) {
  final workerReceivePort = ReceivePort();
  mainSendPort.send(workerReceivePort.sendPort);

  Interpreter? interpreter;
  List<int> inputShape = const [];
  List<int> outputShape = const [];
  TensorType inputType = TensorType.float32;
  TensorType outputType = TensorType.float32;
  double outputScale = 0.0;
  int outputZeroPoint = 0;
  bool isNchw = false;
  int targetSize = 320;
  double confidenceThreshold = 0.25;
  double iouThreshold = 0.45;
  int maxDigits = 6;

  workerReceivePort.listen((message) {
    if (message is! Map<String, dynamic>) return;
    final type = message['type'] as String?;

    if (type == 'dispose') {
      interpreter?.close();
      interpreter = null;
      workerReceivePort.close();
      return;
    }

    if (type == 'init') {
      try {
        confidenceThreshold =
            (message['confidenceThreshold'] as num?)?.toDouble() ?? 0.25;
        iouThreshold = (message['iouThreshold'] as num?)?.toDouble() ?? 0.45;
        maxDigits = message['maxDigits'] as int? ?? 6;

        final ttd = message['modelBytes'] as TransferableTypedData;
        final modelBytes = ttd.materialize().asUint8List();

        final options = InterpreterOptions()..threads = 4;
        final interp = Interpreter.fromBuffer(modelBytes, options: options);
        interp.allocateTensors();

        final inTensor = interp.getInputTensor(0);
        final outTensor = interp.getOutputTensor(0);
        inputShape = inTensor.shape;
        outputShape = outTensor.shape;
        inputType = inTensor.type;
        outputType = outTensor.type;
        outputScale = outTensor.params.scale;
        outputZeroPoint = outTensor.params.zeroPoint;
        isNchw = inputShape.length == 4 && inputShape[1] == 3;
        targetSize = inputShape.length == 4
            ? (isNchw ? inputShape[2] : inputShape[1])
            : 320;
        interpreter = interp;

        mainSendPort.send({
          'type': 'init_ok',
          'inputShape': inputShape,
          'outputShape': outputShape,
          'targetSize': targetSize,
        });
      } catch (error) {
        mainSendPort.send({'type': 'init_error', 'error': error.toString()});
      }
      return;
    }

    if (type == 'infer_jpeg' || type == 'infer_yuv') {
      final id = message['id'] as int;
      final interp = interpreter;
      if (interp == null) {
        mainSendPort.send({
          'type': 'result',
          'id': id,
          'readingString': '',
          'easternArabic': '',
          'rawValue': 0,
          'averageConfidence': 0.0,
          'detections': const <Map<String, Object?>>[],
        });
        return;
      }

      try {
        _WorkerPreprocessed? prep;
        if (type == 'infer_jpeg') {
          final jpegBytes =
              (message['bytes'] as TransferableTypedData).materialize().asUint8List();
          final cropRoi = message['cropRoi'] as bool? ?? true;
          prep = _workerDecodeJpeg(jpegBytes, targetSize: targetSize, cropRoi: cropRoi);
        } else {
          prep = _workerConvertYuvOrBgra(message, targetSize: targetSize);
        }

        if (prep == null) {
          mainSendPort.send({
            'type': 'result',
            'id': id,
            'readingString': '',
            'easternArabic': '',
            'rawValue': 0,
            'averageConfidence': 0.0,
            'detections': const <Map<String, Object?>>[],
          });
          return;
        }

        final floatData = isNchw ? prep.toNchw() : prep.tensorBuffer;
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
        final Object outputFormatted = outputType == TensorType.uint8
            ? Uint8List(outputCount).reshape<int>(outputShape)
            : List<double>.filled(outputCount, 0.0).reshape<double>(outputShape);

        interp.run(inputFormatted, outputFormatted);

        final flat = <double>[];
        _workerFlatten(outputFormatted, flat);
        if (outputType == TensorType.uint8 && outputScale > 0) {
          for (var i = 0; i < flat.length; i++) {
            flat[i] = (flat[i] - outputZeroPoint) * outputScale;
          }
        }

        final payload = _workerDecodeAndSort(
          id: id,
          outputFlat: flat,
          outputShape: outputShape,
          prep: prep,
          confidenceThreshold: confidenceThreshold,
          iouThreshold: iouThreshold,
          maxDigits: maxDigits,
        );
        mainSendPort.send(payload);
      } catch (_) {
        mainSendPort.send({
          'type': 'result',
          'id': id,
          'readingString': '',
          'easternArabic': '',
          'rawValue': 0,
          'averageConfidence': 0.0,
          'detections': const <Map<String, Object?>>[],
        });
      }
    }
  });
}

class _WorkerPreprocessed {
  const _WorkerPreprocessed({
    required this.tensorBuffer,
    required this.gain,
    required this.padX,
    required this.padY,
    required this.originalWidth,
    required this.originalHeight,
    required this.targetSize,
  });

  final Float32List tensorBuffer;
  final double gain;
  final double padX;
  final double padY;
  final int originalWidth;
  final int originalHeight;
  final int targetSize;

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

_WorkerPreprocessed? _workerDecodeJpeg(
  Uint8List jpegBytes, {
  required int targetSize,
  required bool cropRoi,
}) {
  final raw = img.decodeImage(jpegBytes);
  if (raw == null) return null;
  var decoded = img.bakeOrientation(raw);

  if (cropRoi) {
    final imgW = decoded.width;
    final imgH = decoded.height;
    final cropX = (0.05 * imgW).round().clamp(0, imgW - 1);
    final cropY = (0.40 * imgH).round().clamp(0, imgH - 1);
    final cropW = (0.90 * imgW).round().clamp(1, imgW - cropX);
    final cropH = (0.20 * imgH).round().clamp(1, imgH - cropY);
    decoded = img.copyCrop(decoded, x: cropX, y: cropY, width: cropW, height: cropH);
  }

  final rgbBytes = decoded.getBytes(order: img.ChannelOrder.rgb);
  return _workerLetterboxRgb(
    rgbBytes,
    origW: decoded.width,
    origH: decoded.height,
    targetSize: targetSize,
  );
}

_WorkerPreprocessed? _workerConvertYuvOrBgra(
  Map<String, dynamic> msg, {
  required int targetSize,
}) {
  final w = msg['width'] as int;
  final h = msg['height'] as int;
  final isBgra = msg['isBgra'] as bool;
  final rgbBytes = Uint8List(w * h * 3);

  if (isBgra) {
    final bgra = (msg['p0'] as TransferableTypedData).materialize().asUint8List();
    final stride = msg['p0Stride'] as int;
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
    final yBytes = (msg['p0'] as TransferableTypedData).materialize().asUint8List();
    final uBytes = (msg['p1'] as TransferableTypedData).materialize().asUint8List();
    final vBytes = (msg['p2'] as TransferableTypedData).materialize().asUint8List();
    final yStride = msg['p0Stride'] as int;
    final uStride = msg['p1Stride'] as int;
    final vStride = msg['p2Stride'] as int;
    final uPixelStride = msg['p1PixelStride'] as int;
    final vPixelStride = msg['p2PixelStride'] as int;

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
        final dstIdx = dstRow + (x * 3);
        rgbBytes[dstIdx] = (yp + ((1436 * vp) >> 10)).clamp(0, 255);
        rgbBytes[dstIdx + 1] = (yp - ((352 * up + 731 * vp) >> 10)).clamp(0, 255);
        rgbBytes[dstIdx + 2] = (yp + ((1815 * up) >> 10)).clamp(0, 255);
      }
    }
  }

  return _workerLetterboxRgb(rgbBytes, origW: w, origH: h, targetSize: targetSize);
}

_WorkerPreprocessed _workerLetterboxRgb(
  Uint8List bytes, {
  required int origW,
  required int origH,
  required int targetSize,
}) {
  final w = origW.clamp(1, 100000);
  final h = origH.clamp(1, 100000);
  final gain = (targetSize / w < targetSize / h) ? (targetSize / w) : (targetSize / h);
  final newW = (w * gain).round().clamp(1, targetSize);
  final newH = (h * gain).round().clamp(1, targetSize);
  final padX = (targetSize - newW) / 2.0;
  final padY = (targetSize - newH) / 2.0;
  final padXInt = padX.round();
  final padYInt = padY.round();

  final tensorBuffer = Float32List(targetSize * targetSize * 3);
  if (bytes.length >= w * h * 3) {
    for (var y = 0; y < newH; y++) {
      final srcY = ((y / newH) * h).floor().clamp(0, h - 1);
      final dstY = y + padYInt;
      if (dstY < 0 || dstY >= targetSize) continue;
      for (var x = 0; x < newW; x++) {
        final srcX = ((x / newW) * w).floor().clamp(0, w - 1);
        final dstX = x + padXInt;
        if (dstX < 0 || dstX >= targetSize) continue;
        final srcIdx = (srcY * w + srcX) * 3;
        final dstIdx = (dstY * targetSize + dstX) * 3;
        tensorBuffer[dstIdx] = bytes[srcIdx] / 255.0;
        tensorBuffer[dstIdx + 1] = bytes[srcIdx + 1] / 255.0;
        tensorBuffer[dstIdx + 2] = bytes[srcIdx + 2] / 255.0;
      }
    }
  }

  return _WorkerPreprocessed(
    tensorBuffer: tensorBuffer,
    gain: gain,
    padX: padX,
    padY: padY,
    originalWidth: w,
    originalHeight: h,
    targetSize: targetSize,
  );
}

void _workerFlatten(dynamic node, List<double> out) {
  if (node is List) {
    for (final item in node) {
      _workerFlatten(item, out);
    }
  } else if (node is num) {
    out.add(node.toDouble());
  }
}

Map<String, dynamic> _workerDecodeAndSort({
  required int id,
  required List<double> outputFlat,
  required List<int> outputShape,
  required _WorkerPreprocessed prep,
  required double confidenceThreshold,
  required double iouThreshold,
  required int maxDigits,
}) {
  final candidates = <Map<String, dynamic>>[];
  final size = prep.targetSize.toDouble();

  void addCandidate(int classId, double conf, double normCx, double normCy, double normW, double normH) {
    final origCx = ((normCx * size) - prep.padX) / prep.gain;
    final origCy = ((normCy * size) - prep.padY) / prep.gain;
    final origW = (normW * size) / prep.gain;
    final origH = (normH * size) / prep.gain;
    final halfW = origW / 2.0;
    final halfH = origH / 2.0;
    candidates.add({
      'classId': classId,
      'confidence': conf,
      'xCenter': origCx / prep.originalWidth,
      'yCenter': origCy / prep.originalHeight,
      'width': origW / prep.originalWidth,
      'height': origH / prep.originalHeight,
      'left': origCx - halfW,
      'top': origCy - halfH,
      'right': origCx + halfW,
      'bottom': origCy + halfH,
    });
  }

  if (outputShape.length == 3 && outputShape[2] == 6) {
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

      final isCorner = x2 > x1 && y2 > y1;
      final rawCx = isCorner ? (x1 + x2) / 2.0 : x1;
      final rawCy = isCorner ? (y1 + y2) / 2.0 : y1;
      final rawW = isCorner ? (x2 - x1) : x2;
      final rawH = isCorner ? (y2 - y1) : y2;

      if (rawCx > 1.5 || rawCy > 1.5 || rawW > 1.5 || rawH > 1.5) {
        usesPixelCoords = true;
      }
      rawBoxes.add((classId: classId, conf: conf, cx: rawCx, cy: rawCy, w: rawW, h: rawH));
    }
    for (final b in rawBoxes) {
      addCandidate(
        b.classId,
        b.conf,
        usesPixelCoords ? b.cx / size : b.cx,
        usesPixelCoords ? b.cy / size : b.cy,
        usesPixelCoords ? b.w / size : b.w,
        usesPixelCoords ? b.h / size : b.h,
      );
    }
  } else if (outputShape.length == 3) {
    final isChannelFirst = outputShape[1] == 14 || outputShape[1] == 15;
    final numChannels = isChannelFirst ? outputShape[1] : outputShape[2];
    final numAnchors = isChannelFirst ? outputShape[2] : outputShape[1];
    final hasObjectness = numChannels == 15;
    final classOffset = hasObjectness ? 5 : 4;
    final rawAnchors = <({int classId, double conf, double cx, double cy, double w, double h})>[];
    var usesPixelCoords = false;

    for (var anchor = 0; anchor < numAnchors; anchor++) {
      double readAt(int ch) {
        final idx = isChannelFirst ? (ch * numAnchors) + anchor : (anchor * numChannels) + ch;
        return idx < outputFlat.length ? outputFlat[idx] : 0.0;
      }

      final obj = hasObjectness ? readAt(4) : 1.0;
      var bestClassId = 0;
      var maxProb = 0.0;
      for (var c = 0; c < 10; c++) {
        final p = obj * readAt(classOffset + c);
        if (p > maxProb) {
          maxProb = p;
          bestClassId = c;
        }
      }
      if (maxProb < confidenceThreshold) continue;

      final cx = readAt(0);
      final cy = readAt(1);
      final w = readAt(2);
      final h = readAt(3);
      if (cx > 1.5 || cy > 1.5 || w > 1.5 || h > 1.5) {
        usesPixelCoords = true;
      }
      rawAnchors.add((classId: bestClassId, conf: maxProb, cx: cx, cy: cy, w: w, h: h));
    }
    for (final b in rawAnchors) {
      addCandidate(
        b.classId,
        b.conf,
        usesPixelCoords ? b.cx / size : b.cx,
        usesPixelCoords ? b.cy / size : b.cy,
        usesPixelCoords ? b.w / size : b.w,
        usesPixelCoords ? b.h / size : b.h,
      );
    }
  }

  // NMS (2D IoU + 1D horizontal drum-slot overlap)
  final sortedConf = candidates.sortedByDescending((d) => d['confidence'] as double).toList();
  final keep = <Map<String, dynamic>>[];
  final suppressed = List<bool>.filled(sortedConf.length, false);
  for (var i = 0; i < sortedConf.length; i++) {
    if (suppressed[i]) continue;
    final cur = sortedConf[i];
    keep.add(cur);
    for (var j = i + 1; j < sortedConf.length; j++) {
      if (suppressed[j]) continue;
      if (_workerIoU(cur, sortedConf[j]) > iouThreshold ||
          _workerHorizontalOverlap(cur, sortedConf[j])) {
        suppressed[j] = true;
      }
    }
  }

  var capped = keep;
  if (capped.length > maxDigits) {
    capped = capped.sortedByDescending((d) => d['confidence'] as double).take(maxDigits).toList();
  }
  final ltr = capped.sortedBy((d) => d['left'] as double).toList();

  final readingString = ltr.map((d) => '${d['classId']}').join();
  final easternArabic = ltr
      .map((d) => MeterDigitDetection.easternNumerals[d['classId'] as int])
      .join();
  final rawValue = readingString.toIntOrNull() ?? 0;
  final avgConf = ltr.isNotEmpty ? ltr.averageBy((d) => d['confidence'] as double) : 0.0;

  return {
    'type': 'result',
    'id': id,
    'readingString': readingString,
    'easternArabic': easternArabic,
    'rawValue': rawValue,
    'averageConfidence': avgConf,
    'detections': ltr,
  };
}

double _workerIoU(Map<String, dynamic> a, Map<String, dynamic> b) {
  final interLeft = (a['left'] as double) > (b['left'] as double) ? a['left'] as double : b['left'] as double;
  final interTop = (a['top'] as double) > (b['top'] as double) ? a['top'] as double : b['top'] as double;
  final interRight = (a['right'] as double) < (b['right'] as double) ? a['right'] as double : b['right'] as double;
  final interBottom = (a['bottom'] as double) < (b['bottom'] as double) ? a['bottom'] as double : b['bottom'] as double;

  final w = interRight - interLeft;
  final h = interBottom - interTop;
  if (w <= 0 || h <= 0) return 0.0;
  final interArea = w * h;
  final areaA = ((a['right'] as double) - (a['left'] as double)) * ((a['bottom'] as double) - (a['top'] as double));
  final areaB = ((b['right'] as double) - (b['left'] as double)) * ((b['bottom'] as double) - (b['top'] as double));
  final union = areaA + areaB - interArea;
  return union <= 0 ? 0.0 : interArea / union;
}

bool _workerHorizontalOverlap(Map<String, dynamic> a, Map<String, dynamic> b) {
  final aLeft = a['left'] as double;
  final aRight = a['right'] as double;
  final bLeft = b['left'] as double;
  final bRight = b['right'] as double;
  final overlapX = (aRight < bRight ? aRight : bRight) -
      (aLeft > bLeft ? aLeft : bLeft);
  if (overlapX <= 0) return false;
  final aW = aRight - aLeft;
  final bW = bRight - bLeft;
  final minW = aW < bW ? aW : bW;
  if (minW <= 0 || overlapX / minW < 0.65) return false;
  final aTop = a['top'] as double;
  final aBottom = a['bottom'] as double;
  final bTop = b['top'] as double;
  final bBottom = b['bottom'] as double;
  final aCy = (aTop + aBottom) / 2.0;
  final bCy = (bTop + bBottom) / 2.0;
  final maxH = (aBottom - aTop) > (bBottom - bTop) ? (aBottom - aTop) : (bBottom - bTop);
  return (aCy - bCy).abs() <= maxH * 0.6;
}
