import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/history_controller.dart';
import '../controllers/scanner_controller.dart';
import 'history_screen.dart';
import 'widgets/camera_overlay_painter.dart';

/// Main Guided ROI Camera Scanner Screen for Egyptian Mechanical Electricity Meters.
class ScannerScreen extends StatelessWidget {
  const ScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scanner = Get.put(ScannerController());
    final history = Get.put(HistoryController());

    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          scanner.updateLayout(size);

          return Stack(
            fit: StackFit.expand,
            children: [
              // 1. Camera Preview or Fallback View
              Obx(() {
                if (scanner.isCameraInitialized.value && scanner.cameraController != null) {
                  return Center(
                    child: CameraPreview(scanner.cameraController!),
                  );
                } else {
                  return Container(
                    color: const Color(0xFF0F172A),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.camera_alt_outlined, size: 64, color: Colors.white.withValues(alpha: 0.3)),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Text(
                              scanner.statusMessage.value,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white70, fontSize: 14),
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: scanner.pickFromGallery,
                            icon: const Icon(Icons.photo_library),
                            label: const Text('Import Meter Image from Gallery'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00E676),
                              foregroundColor: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
              }),

              // 2. Guided 4.5:1 ROI Rectangular Mask & Drum Slot Guides
              CustomPaint(
                painter: CameraOverlayPainter(
                  roiRect: scanner.roiRect,
                  numDrums: 7, // 6 black integer drums + 1 red decimal drum
                ),
              ),

              // 3. Alignment Hint Label
              Positioned(
                top: scanner.roiRect.top - 46,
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
                        Icon(Icons.center_focus_strong, color: Color(0xFF00E676), size: 16),
                        SizedBox(width: 8),
                        Text(
                          'Align drums (ignore red fraction drum)',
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

              // 4. Top Action Bar: Torch, Gallery, Title
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      // Torch / Flashlight Toggle
                      Obx(() => _CircleIconButton(
                            icon: scanner.isTorchOn.value ? Icons.flash_on : Icons.flash_off,
                            color: scanner.isTorchOn.value ? Colors.amber : Colors.white70,
                            tooltip: 'Flashlight (for dark stairwells)',
                            onPressed: scanner.toggleTorch,
                          )),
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
                      // Gallery Import
                      _CircleIconButton(
                        icon: Icons.photo_library_outlined,
                        color: Colors.white,
                        tooltip: 'Import from Gallery',
                        onPressed: scanner.pickFromGallery,
                      ),
                    ],
                  ),
                ),
              ),

              // 5. Bottom Navigation & Capture Controls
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
                        // History Screen Button
                        Obx(() => Stack(
                              clipBehavior: Clip.none,
                              children: [
                                _CircleIconButton(
                                  icon: Icons.history,
                                  color: Colors.white,
                                  size: 52,
                                  tooltip: 'History & Consumption',
                                  onPressed: () => Get.to(() => const HistoryScreen()),
                                ),
                                if (history.readings.isNotEmpty)
                                  Positioned(
                                    top: -2,
                                    right: -2,
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF00E676),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '${history.readings.length}',
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            )),

                        // Shutter Capture Button
                        Obx(() => GestureDetector(
                              onTap: scanner.isProcessing.value ? null : scanner.captureAndScan,
                              child: Container(
                                width: 78,
                                height: 78,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 4),
                                  color: scanner.isProcessing.value
                                      ? Colors.grey
                                      : const Color(0xFF00E676),
                                ),
                                child: Center(
                                  child: scanner.isProcessing.value
                                      ? const SizedBox(
                                          width: 32,
                                          height: 32,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 3,
                                          ),
                                        )
                                      : const Icon(Icons.camera_alt, color: Colors.black, size: 36),
                                ),
                              ),
                            )),

                        // Gallery Button (Quick Access)
                        _CircleIconButton(
                          icon: Icons.collections,
                          color: Colors.white70,
                          size: 52,
                          tooltip: 'Gallery',
                          onPressed: scanner.pickFromGallery,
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
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;
  final String tooltip;
  final double size;

  const _CircleIconButton({
    required this.icon,
    required this.color,
    required this.onPressed,
    required this.tooltip,
    this.size = 46,
  });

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
