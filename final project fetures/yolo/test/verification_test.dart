import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yolo/models/detection_result.dart';

void main() {
  group('Verification & 6-Digit Checks', () {
    test('Detections sorted strictly by box.left match physical meter order', () {
      final d1 = DetectionResult(
        classId: 0,
        className: '0',
        confidence: 0.95,
        xCenter: 0.15,
        yCenter: 0.5,
        width: 0.1,
        height: 0.4,
        rect: const Rect.fromLTWH(10, 20, 10, 30), // left = 10
      );
      final d2 = DetectionResult(
        classId: 2,
        className: '2',
        confidence: 0.95,
        xCenter: 0.35,
        yCenter: 0.5,
        width: 0.1,
        height: 0.4,
        rect: const Rect.fromLTWH(30, 20, 10, 30), // left = 30
      );
      final d3 = DetectionResult(
        classId: 7,
        className: '7',
        confidence: 0.95,
        xCenter: 0.85,
        yCenter: 0.5,
        width: 0.1,
        height: 0.4,
        rect: const Rect.fromLTWH(80, 20, 10, 30), // left = 80
      );

      final list = [d3, d1, d2];
      list.sort((a, b) => a.rect.left.compareTo(b.rect.left));

      final reading = list.map((d) => d.classId.toString()).join();
      expect(reading, '027');
    });

    test('6-digit validation logic correctly accepts 6-digit readings and rejects others', () {
      bool isValid6Digits(String input) {
        final cleanDigits = DetectionResult.convertToWestern(input.trim());
        return cleanDigits.length == 6 && int.tryParse(cleanDigits) != null;
      }

      // Valid cases
      expect(isValid6Digits('045218'), isTrue);
      expect(isValid6Digits('٠٤٥٢١٨'), isTrue);
      expect(isValid6Digits('000000'), isTrue);
      expect(isValid6Digits('999999'), isTrue);

      // Invalid cases (fewer or more digits, or non-numeric)
      expect(isValid6Digits('45218'), isFalse); // 5 digits
      expect(isValid6Digits('0452189'), isFalse); // 7 digits
      expect(isValid6Digits(''), isFalse);
      expect(isValid6Digits('04521a'), isFalse);
      expect(isValid6Digits('٠٤٥٢١'), isFalse); // 5 Eastern digits
    });
  });
}
