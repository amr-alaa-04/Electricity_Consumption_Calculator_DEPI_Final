import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import 'controllers/reading_scanner_controller.dart';
import 'controllers/readings_controller.dart';

/// Standalone full-screen YOLO-style guided ROI camera scanner for
/// Egyptian mechanical electricity meters (6-digit 4.5:1 horizontal slot guide).
class MeterScannerScreen extends StatefulWidget {
  const MeterScannerScreen({super.key});

  @override
  State<MeterScannerScreen> createState() => _MeterScannerScreenState();
}

class _MeterScannerScreenState extends State<MeterScannerScreen>
    with WidgetsBindingObserver {
  late final ReadingScannerController _scanner;
  late final ReadingsController _readings;
  bool _ownsScannerController = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!Get.isRegistered<ReadingScannerController>()) {
      ReadingScannerBinding().dependencies();
      _ownsScannerController = true;
    }
    if (!Get.isRegistered<ReadingsController>()) {
      ReadingsBinding().dependencies();
    }
    _scanner = Get.find<ReadingScannerController>();
    _readings = Get.find<ReadingsController>();
    unawaited(_initAndStartAutoScan());
  }

  Future<void> _initAndStartAutoScan() async {
    final ready = await _scanner.ensureCameraInitialized();
    if (!mounted || !ready) return;
    _startAutoScan();
  }

  void _startAutoScan() {
    if (!mounted || !_scanner.isCameraInitialized.value) return;
    _scanner.startAutoScan(
      onLocked: (result) {
        _readings.handleAutoCapturedReading(result);
        if (mounted) context.pop();
      },
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _scanner.stopAutoScan();
    } else if (state == AppLifecycleState.resumed) {
      if (_scanner.isCameraInitialized.value) {
        _startAutoScan();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scanner.stopAutoScan();
    if (_ownsScannerController && Get.isRegistered<ReadingScannerController>()) {
      Get.delete<ReadingScannerController>(force: true);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scanner = _scanner;
    final readings = _readings;

    return PopScope(
      onPopInvokedWithResult: (_, _) => scanner.stopAutoScan(),
      child: Scaffold(
      key: const ValueKey('meter-scanner-screen'),
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final roiRect = scanner.computeRoiRect(size);

          return Stack(
            fit: StackFit.expand,
            children: [
              // 1. Live Camera Preview
              Obx(() {
                final cam = scanner.cameraController;
                if (scanner.isCameraInitialized.value &&
                    cam != null &&
                    cam.value.isInitialized) {
                  return Center(
                    child: CameraPreview(cam),
                  );
                }

                return Container(
                  color: const Color(0xFF0F172A),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.camera_alt_outlined,
                          size: 64,
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            scanner.scannerError.value ??
                                'جارِ تشغيل الكاميرا...\nAlign mechanical meter inside frame',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

              // 2. Guided 4.5:1 ROI Rectangular Mask & 6 Drum Slot Guides
              CustomPaint(
                painter: _YoloCameraOverlayPainter(
                  roiRect: roiRect,
                  numDrums: 6,
                ),
              ),

              // 3. Alignment Hint Label
              Positioned(
                top: roiRect.top - 46,
                left: 20,
                right: 20,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.70),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.center_focus_strong,
                          color: Color(0xFF00E676),
                          size: 16,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'محاذاة الـ 6 خانات داخل الإطار (Align 6 digits)',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 4. Top Action Bar: Torch, Title, Close
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Obx(
                        () => _CircleIconButton(
                          icon: scanner.isFlashOn.value
                              ? Icons.flash_on
                              : Icons.flash_off,
                          color: scanner.isFlashOn.value
                              ? Colors.amber
                              : Colors.white70,
                          tooltip: 'Flashlight',
                          onPressed: scanner.toggleFlash,
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'Meter Reader',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Spacer(),
                      _CircleIconButton(
                        icon: Icons.close,
                        color: Colors.white,
                        tooltip: 'Close',
                        onPressed: () {
                          scanner.stopAutoScan();
                          context.pop();
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // 5. Bottom Navigation & Shutter Capture Controls
              Positioned(
                bottom: 30,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _CircleIconButton(
                          icon: Icons.history,
                          color: Colors.white,
                          size: 52,
                          tooltip: 'Reading History',
                          onPressed: () async {
                            scanner.stopAutoScan();
                            await context.push('/reading-history');
                            if (mounted) _startAutoScan();
                          },
                        ),
                        Obx(() {
                          final busy =
                              scanner.isCapturing.value ||
                              readings.isOcrProcessing.value;
                          return GestureDetector(
                            onTap: busy
                                ? null
                                : () async {
                                    final result = await scanner.captureAndInferOnWorker();
                                    if (!context.mounted) return;
                                    if (result != null && result.readingString.isNotEmpty) {
                                      readings.handleAutoCapturedReading(result);
                                      context.pop();
                                    } else {
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'No digits detected. Align meter drums inside the frame and try again.',
                                            ),
                                          ),
                                        );
                                    }
                                  },
                            child: Container(
                              width: 78,
                              height: 78,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 4),
                                color: busy
                                    ? Colors.grey
                                    : const Color(0xFF00E676),
                              ),
                              child: Center(
                                child: busy
                                    ? const SizedBox(
                                        width: 32,
                                        height: 32,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 3,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.camera_alt,
                                        color: Colors.black,
                                        size: 36,
                                      ),
                              ),
                            ),
                          );
                        }),
                        _CircleIconButton(
                          icon: Icons.refresh,
                          color: Colors.white70,
                          size: 52,
                          tooltip: 'Reset Camera',
                          onPressed: () async {
                            await scanner.resetScanner();
                            if (mounted) _startAutoScan();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.color,
    required this.onPressed,
    required this.tooltip,
    this.size = 46,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onPressed;
  final String tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(size / 2),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withValues(alpha: 0.55),
            border: Border.all(color: Colors.white12),
          ),
          child: Icon(icon, color: color, size: size * 0.52),
        ),
      ),
    );
  }
}

/// CustomPainter matching the YOLO CameraOverlayPainter: darkened scrim outside
/// the 4.5:1 ROI box, emerald green corner brackets, and 6 drum slot guides.
class _YoloCameraOverlayPainter extends CustomPainter {
  const _YoloCameraOverlayPainter({
    required this.roiRect,
    this.numDrums = 6,
  });

  final Rect roiRect;
  final int numDrums;

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.65)
      ..style = PaintingStyle.fill;

    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(roiRect, const Radius.circular(8)))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(backgroundPath, backgroundPaint);

    final borderPaint = Paint()
      ..color = const Color(0xFF00E676).withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawRRect(
      RRect.fromRectAndRadius(roiRect, const Radius.circular(8)),
      borderPaint,
    );

    final cornerPaint = Paint()
      ..color = const Color(0xFF00E676)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final cornerLen = roiRect.height * 0.28;
    canvas.drawLine(Offset(roiRect.left, roiRect.top + cornerLen), Offset(roiRect.left, roiRect.top), cornerPaint);
    canvas.drawLine(Offset(roiRect.left, roiRect.top), Offset(roiRect.left + cornerLen, roiRect.top), cornerPaint);
    canvas.drawLine(Offset(roiRect.right - cornerLen, roiRect.top), Offset(roiRect.right, roiRect.top), cornerPaint);
    canvas.drawLine(Offset(roiRect.right, roiRect.top), Offset(roiRect.right, roiRect.top + cornerLen), cornerPaint);
    canvas.drawLine(Offset(roiRect.left, roiRect.bottom - cornerLen), Offset(roiRect.left, roiRect.bottom), cornerPaint);
    canvas.drawLine(Offset(roiRect.left, roiRect.bottom), Offset(roiRect.left + cornerLen, roiRect.bottom), cornerPaint);
    canvas.drawLine(Offset(roiRect.right - cornerLen, roiRect.bottom), Offset(roiRect.right, roiRect.bottom), cornerPaint);
    canvas.drawLine(Offset(roiRect.right, roiRect.bottom), Offset(roiRect.right, roiRect.bottom - cornerLen), cornerPaint);

    final drumWidth = roiRect.width / numDrums;
    final tickLen = roiRect.height * 0.20;
    final slotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (var i = 1; i < numDrums; i++) {
      final x = roiRect.left + i * drumWidth;
      canvas.drawLine(Offset(x, roiRect.top), Offset(x, roiRect.top + tickLen), slotPaint);
      canvas.drawLine(Offset(x, roiRect.bottom - tickLen), Offset(x, roiRect.bottom), slotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _YoloCameraOverlayPainter oldDelegate) =>
      oldDelegate.roiRect != roiRect || oldDelegate.numDrums != numDrums;
}
