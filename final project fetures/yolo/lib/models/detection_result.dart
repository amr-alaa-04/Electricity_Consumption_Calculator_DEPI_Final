import 'package:flutter/material.dart';

/// Represents a single detected digit bounding box from the YOLO model.
class DetectionResult {
  final int classId;
  final String className;
  final double confidence;
  final double xCenter;
  final double yCenter;
  final double width;
  final double height;
  final Rect rect;

  const DetectionResult({
    required this.classId,
    required this.className,
    required this.confidence,
    required this.xCenter,
    required this.yCenter,
    required this.width,
    required this.height,
    required this.rect,
  });

  /// Eastern Arabic numeral mapping table: 0 -> ٠, ..., 9 -> ٩
  static const List<String> easternNumerals = [
    '٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'
  ];

  /// Returns the single Eastern Arabic character for this detection's classId
  String get easternArabic {
    if (classId >= 0 && classId < easternNumerals.length) {
      return easternNumerals[classId];
    }
    return className;
  }

  /// Converts a Western numeric string (e.g. "045218") to Eastern Arabic ("٠٤٥٢١٨")
  static String convertToEastern(String text) {
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      final codeUnit = text.codeUnitAt(i);
      // '0' is ASCII 48
      if (codeUnit >= 48 && codeUnit <= 57) {
        buffer.write(easternNumerals[codeUnit - 48]);
      } else {
        buffer.write(text[i]);
      }
    }
    return buffer.toString();
  }

  /// Converts an Eastern Arabic numeric string ("٠٤٥٢١٨") to Western ("045218")
  static String convertToWestern(String text) {
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      final ch = text[i];
      final idx = easternNumerals.indexOf(ch);
      if (idx != -1) {
        buffer.write(idx);
      } else {
        buffer.write(ch);
      }
    }
    return buffer.toString();
  }

  Map<String, dynamic> toJson() {
    return {
      'classId': classId,
      'className': className,
      'confidence': confidence,
      'xCenter': xCenter,
      'yCenter': yCenter,
      'width': width,
      'height': height,
      'rect': {
        'left': rect.left,
        'top': rect.top,
        'right': rect.right,
        'bottom': rect.bottom,
      },
    };
  }

  @override
  String toString() {
    return 'DetectionResult(class: $className ($easternArabic), conf: ${(confidence * 100).toStringAsFixed(1)}%, xCenter: ${xCenter.toStringAsFixed(3)})';
  }
}
