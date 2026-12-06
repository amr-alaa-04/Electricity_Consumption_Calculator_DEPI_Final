import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yolo/models/detection_result.dart';
import 'package:yolo/models/meter_reading.dart';
import 'package:yolo/services/meter_preprocessor.dart';

void main() {
  group('Eastern Arabic & Western Numeral Conversions', () {
    test('Converts Western numeric string to Eastern Arabic string correctly', () {
      expect(DetectionResult.convertToEastern('045218'), '٠٤٥٢١٨');
      expect(DetectionResult.convertToEastern('0123456789'), '٠١٢٣٤٥٦٧٨٩');
      expect(DetectionResult.convertToEastern('999'), '٩٩٩');
    });

    test('Converts Eastern Arabic string back to Western string correctly', () {
      expect(DetectionResult.convertToWestern('٠٤٥٢١٨'), '045218');
      expect(DetectionResult.convertToWestern('٠١٢٣٤٥٦٧٨٩'), '0123456789');
      expect(DetectionResult.convertToWestern('٩٩٩'), '999');
    });

    test('DetectionResult returns proper eastern numeral for classId', () {
      for (int i = 0; i < 10; i++) {
        final detection = DetectionResult(
          classId: i,
          className: i.toString(),
          confidence: 0.95,
          xCenter: 0.1 * i,
          yCenter: 0.5,
          width: 0.08,
          height: 0.3,
          rect: Rect.fromLTWH(10.0 * i, 20.0, 30.0, 40.0),
        );
        expect(detection.easternArabic, DetectionResult.easternNumerals[i]);
      }
    });
  });

  group('Strict Left-to-Right Sorting of Detections', () {
    test('Detections sorted strictly by xCenter produce correct reading string', () {
      // Simulate raw detections arriving in arbitrary order
      final rawDetections = [
        DetectionResult(
          classId: 2,
          className: '2',
          confidence: 0.96,
          xCenter: 0.52, // 4th
          yCenter: 0.5,
          width: 0.08,
          height: 0.4,
          rect: Rect.zero,
        ),
        DetectionResult(
          classId: 0,
          className: '0',
          confidence: 0.98,
          xCenter: 0.12, // 1st
          yCenter: 0.5,
          width: 0.08,
          height: 0.4,
          rect: Rect.zero,
        ),
        DetectionResult(
          classId: 8,
          className: '8',
          confidence: 0.91,
          xCenter: 0.78, // 6th
          yCenter: 0.5,
          width: 0.08,
          height: 0.4,
          rect: Rect.zero,
        ),
        DetectionResult(
          classId: 4,
          className: '4',
          confidence: 0.94,
          xCenter: 0.25, // 2nd
          yCenter: 0.5,
          width: 0.08,
          height: 0.4,
          rect: Rect.zero,
        ),
        DetectionResult(
          classId: 1,
          className: '1',
          confidence: 0.95,
          xCenter: 0.65, // 5th
          yCenter: 0.5,
          width: 0.08,
          height: 0.4,
          rect: Rect.zero,
        ),
        DetectionResult(
          classId: 5,
          className: '5',
          confidence: 0.97,
          xCenter: 0.38, // 3rd
          yCenter: 0.5,
          width: 0.08,
          height: 0.4,
          rect: Rect.zero,
        ),
      ];

      // Sort strictly from Left to Right by xCenter
      rawDetections.sort((a, b) => a.xCenter.compareTo(b.xCenter));

      // Concatenate sorted digits
      final readingString = rawDetections.map((d) => d.classId.toString()).join();
      final easternString = rawDetections.map((d) => d.easternArabic).join();

      expect(readingString, '045218');
      expect(easternString, '٠٤٥٢١٨');
      expect(int.parse(readingString), 45218);
    });
  });

  group('Letterbox Coordinate Mapping', () {
    test('mapBoxToOriginal accurately inverts letterbox scaling and padding', () {
      const origW = 640;
      const origH = 160;
      const target = 320;

      // Gain = min(320/640, 320/160) = 0.5
      const gain = 320.0 / 640.0; // 0.5
      final scaledW = (origW * gain).round(); // 320
      final scaledH = (origH * gain).round(); // 80
      final padX = (target - scaledW) / 2.0; // 0.0
      final padY = (target - scaledH) / 2.0; // 120.0

      final data = PreprocessedData(
        tensorBuffer: Float32List(0),
        gain: gain,
        padX: padX,
        padY: padY,
        originalWidth: origW,
        originalHeight: origH,
      );

      // Suppose center of canvas (cx = 0.5, cy = 0.5) in 320x320
      // In 320 space: x=160, y=160
      // unpad: x=160, y=160 - 120 = 40
      // scaled back: x = 160 / 0.5 = 320, y = 40 / 0.5 = 80
      final original = data.mapBoxToOriginal(
        normCx: 0.5,
        normCy: 0.5,
        normW: 0.1,
        normH: 0.2,
      );

      expect(original[0], closeTo(320.0, 1e-4));
      expect(original[1], closeTo(80.0, 1e-4));
      expect(original[2], closeTo(64.0, 1e-4));
      expect(original[3], closeTo(128.0, 1e-4));
    });
  });

  group('MeterReading SQLite Model Serialization', () {
    test('toMap and fromMap serialize and deserialize accurately', () {
      final now = DateTime.now();
      final reading = MeterReading(
        id: 42,
        readingString: '045218',
        rawValue: 45218,
        easternArabic: '٠٤٥٢١٨',
        kwhDelta: 142,
        timestamp: now,
        imagePath: '/data/user/0/meter.jpg',
        confidence: 0.945,
      );

      final map = reading.toMap();
      expect(map['id'], 42);
      expect(map['reading_string'], '045218');
      expect(map['raw_value'], 45218);
      expect(map['eastern_arabic'], '٠٤٥٢١٨');
      expect(map['kwh_delta'], 142);
      expect(map['timestamp'], now.toIso8601String());
      expect(map['confidence'], closeTo(0.945, 1e-4));

      final restored = MeterReading.fromMap(map);
      expect(restored.id, reading.id);
      expect(restored.readingString, reading.readingString);
      expect(restored.rawValue, reading.rawValue);
      expect(restored.easternArabic, reading.easternArabic);
      expect(restored.kwhDelta, reading.kwhDelta);
      expect(restored.timestamp, reading.timestamp);
      expect(restored.confidence, closeTo(reading.confidence, 1e-4));
    });
  });
}
