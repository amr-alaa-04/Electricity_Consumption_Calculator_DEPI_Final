import 'package:flutter/material.dart';

/// CustomPainter that renders a darkened scrim mask outside the 4.5:1 ROI box,
/// corner alignment brackets, and vertical mechanical drum alignment guides.
class CameraOverlayPainter extends CustomPainter {
  final Rect roiRect;
  final int numDrums; // typically 6 or 7 drums (5-6 black + 1 red)

  CameraOverlayPainter({
    required this.roiRect,
    this.numDrums = 7,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Semi-transparent dark background mask
    final backgroundPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.65)
      ..style = PaintingStyle.fill;

    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(roiRect, const Radius.circular(8)))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(backgroundPath, backgroundPaint);

    // 2. ROI Outline Box
    final borderPaint = Paint()
      ..color = const Color(0xFF00E676).withValues(alpha: 0.75) // Emerald green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final rrect = RRect.fromRectAndRadius(roiRect, const Radius.circular(8));
    canvas.drawRRect(rrect, borderPaint);

    // 3. Prominent Corner Brackets
    final cornerPaint = Paint()
      ..color = const Color(0xFF00E676)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final cornerLen = roiRect.height * 0.28;
    // Top-Left
    canvas.drawLine(Offset(roiRect.left, roiRect.top + cornerLen), Offset(roiRect.left, roiRect.top), cornerPaint);
    canvas.drawLine(Offset(roiRect.left, roiRect.top), Offset(roiRect.left + cornerLen, roiRect.top), cornerPaint);
    // Top-Right
    canvas.drawLine(Offset(roiRect.right - cornerLen, roiRect.top), Offset(roiRect.right, roiRect.top), cornerPaint);
    canvas.drawLine(Offset(roiRect.right, roiRect.top), Offset(roiRect.right, roiRect.top + cornerLen), cornerPaint);
    // Bottom-Left
    canvas.drawLine(Offset(roiRect.left, roiRect.bottom - cornerLen), Offset(roiRect.left, roiRect.bottom), cornerPaint);
    canvas.drawLine(Offset(roiRect.left, roiRect.bottom), Offset(roiRect.left + cornerLen, roiRect.bottom), cornerPaint);
    // Bottom-Right
    canvas.drawLine(Offset(roiRect.right - cornerLen, roiRect.bottom), Offset(roiRect.right, roiRect.bottom), cornerPaint);
    canvas.drawLine(Offset(roiRect.right, roiRect.bottom), Offset(roiRect.right, roiRect.bottom - cornerLen), cornerPaint);

    // 4. Vertical Drum Slot Guides
    final drumWidth = roiRect.width / numDrums;
    final tickLen = roiRect.height * 0.16;

    final slotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final redDrumPaint = Paint()
      ..color = const Color(0xFFFF5252).withValues(alpha: 0.85) // Red fraction indicator
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (int i = 1; i < numDrums; i++) {
      final x = roiRect.left + i * drumWidth;
      final isRedDivider = (i == numDrums - 1);
      final paint = isRedDivider ? redDrumPaint : slotPaint;

      // Top tick
      canvas.drawLine(Offset(x, roiRect.top), Offset(x, roiRect.top + tickLen), paint);
      // Bottom tick
      canvas.drawLine(Offset(x, roiRect.bottom - tickLen), Offset(x, roiRect.bottom), paint);
    }

    // Subtle red tint on the fractional drum zone (far right)
    final redZoneRect = Rect.fromLTWH(
      roiRect.right - drumWidth,
      roiRect.top,
      drumWidth,
      roiRect.height,
    );
    final redZonePaint = Paint()
      ..color = const Color(0xFFFF1744).withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        redZoneRect,
        topRight: const Radius.circular(8),
        bottomRight: const Radius.circular(8),
      ),
      redZonePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CameraOverlayPainter oldDelegate) {
    return oldDelegate.roiRect != roiRect || oldDelegate.numDrums != numDrums;
  }
}
