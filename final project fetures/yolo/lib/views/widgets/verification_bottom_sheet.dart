import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/history_controller.dart';
import '../../models/detection_result.dart';
import '../../models/meter_reading.dart';
import '../../services/database_service.dart';
import '../../services/yolo_meter_detector.dart';

/// Modal bottom sheet for verifying and manually adjusting detected meter digits before saving.
class VerificationBottomSheet extends StatefulWidget {
  final Uint8List croppedImageBytes;
  final String? imagePath;
  final MeterScanResult scanResult;

  const VerificationBottomSheet({
    super.key,
    required this.croppedImageBytes,
    this.imagePath,
    required this.scanResult,
  });

  @override
  State<VerificationBottomSheet> createState() => _VerificationBottomSheetState();
}

class _VerificationBottomSheetState extends State<VerificationBottomSheet> {
  late TextEditingController _textController;
  int _calculatedDelta = 0;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.scanResult.readingString);
    _computeDelta();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _computeDelta() async {
    final val = int.tryParse(_textController.text.trim()) ?? 0;
    final delta = await DatabaseService.instance.calculateDelta(val);
    if (mounted) {
      setState(() {
        _calculatedDelta = delta;
      });
    }
  }

  Future<void> _onSave() async {
    final text = _textController.text.trim();
    final cleanDigits = DetectionResult.convertToWestern(text);

    if (cleanDigits.length != 6 || int.tryParse(cleanDigits) == null) {
      Get.snackbar(
        'Validation Error',
        'Reading must be exactly 6 digits (e.g. 045218)',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        icon: const Icon(Icons.error_outline, color: Colors.white),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final western = cleanDigits;
      final rawVal = int.parse(western);
      final eastern = DetectionResult.convertToEastern(western);

      final reading = MeterReading(
        readingString: western,
        rawValue: rawVal,
        easternArabic: eastern,
        kwhDelta: _calculatedDelta,
        timestamp: DateTime.now(),
        imagePath: widget.imagePath,
        confidence: widget.scanResult.averageConfidence,
      );

      final historyController = Get.find<HistoryController>();
      await historyController.addReading(reading);

      Get.back(); // Close bottom sheet
      Get.snackbar(
        'Reading Saved',
        'Recorded $western kWh (+$_calculatedDelta kWh)',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF1E293B),
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle, color: Color(0xFF00E676)),
      );
    } catch (e) {
      Get.snackbar('Save Failed', 'Error: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cleanDigits = DetectionResult.convertToWestern(_textController.text.trim());
    final currentEastern = DetectionResult.convertToEastern(cleanDigits);

    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF131722),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header title
            Row(
              children: [
                const Icon(Icons.verified_outlined, color: Color(0xFF00E676), size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Verify Meter Reading',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                // Confidence badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E676).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF00E676).withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    '${(widget.scanResult.averageConfidence * 100).toStringAsFixed(1)}% Conf.',
                    style: const TextStyle(
                      color: Color(0xFF00E676),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Cropped Image Preview with Bounding Box Overlay
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                color: Colors.black,
                child: AspectRatio(
                  aspectRatio: 4.5 / 1.0,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(
                        widget.croppedImageBytes,
                        fit: BoxFit.contain,
                      ),
                      CustomPaint(
                        painter: _DetectionsOverlayPainter(
                          detections: widget.scanResult.detections,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Incomplete Digits Warning Banner (shown when cleanDigits.length != 6)
            if (cleanDigits.length != 6) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.45)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Color(0xFFF59E0B), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Detected ${cleanDigits.length} of 6 digits — please retake or edit manually',
                        style: const TextStyle(
                          color: Color(0xFFFBBF24),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Large Eastern Arabic Display (Strictly LTR to match physical meter drum order)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E2433),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: cleanDigits.length == 6 ? Colors.white12 : const Color(0xFFEF4444).withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'Eastern Arabic Numerals (قراءة العداد)',
                    style: TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  if (cleanDigits.length != 6)
                    const Text(
                      'غير مكتمل — يرجى إعادة الالتقاط (Retake)',
                      style: TextStyle(
                        color: Color(0xFFEF4444),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      textDirection: TextDirection.ltr,
                      children: currentEastern
                          .split('')
                          .map((digit) => Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: Text(
                                  digit,
                                  textDirection: TextDirection.ltr,
                                  style: const TextStyle(
                                    color: Color(0xFF00E676),
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Editable Western Digits Field
            TextField(
              controller: _textController,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600,
                letterSpacing: 4,
              ),
              textAlign: TextAlign.center,
              onChanged: (_) {
                setState(() {});
                _computeDelta();
              },
              decoration: InputDecoration(
                labelText: cleanDigits.length == 6
                    ? 'Standard kWh Reading (Edit if needed)'
                    : 'Reading Incomplete (${cleanDigits.length}/6 digits)',
                labelStyle: TextStyle(
                  color: cleanDigits.length == 6 ? Colors.white70 : const Color(0xFFFCA5A5),
                ),
                prefixIcon: const Icon(Icons.edit, color: Colors.white54),
                filled: true,
                fillColor: const Color(0xFF1E2433),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.white12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF00E676)),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Delta info badge
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.bolt, color: Colors.amber, size: 20),
                const SizedBox(width: 6),
                Text(
                  'Consumption Delta: +$_calculatedDelta kWh',
                  style: const TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Retake'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: (_isSaving || cleanDigits.length != 6) ? null : _onSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cleanDigits.length == 6 ? const Color(0xFF00E676) : Colors.grey[700],
                      foregroundColor: cleanDigits.length == 6 ? Colors.black : Colors.white38,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      _isSaving ? 'Saving...' : 'Confirm & Save',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// CustomPainter for rendering detected digit bounding boxes over cropped preview.
class _DetectionsOverlayPainter extends CustomPainter {
  final List<DetectionResult> detections;

  _DetectionsOverlayPainter({required this.detections});

  @override
  void paint(Canvas canvas, Size size) {
    final boxPaint = Paint()
      ..color = const Color(0xFF00E676)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final fillPaint = Paint()
      ..color = const Color(0xFF00E676).withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;

    for (final d in detections) {
      // Map normalized coordinates [0..1] to preview widget size
      final x1 = (d.xCenter - d.width / 2.0) * size.width;
      final y1 = (d.yCenter - d.height / 2.0) * size.height;
      final w = d.width * size.width;
      final h = d.height * size.height;

      final rect = Rect.fromLTWH(x1, y1, w, h);
      canvas.drawRect(rect, fillPaint);
      canvas.drawRect(rect, boxPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DetectionsOverlayPainter oldDelegate) => true;
}
