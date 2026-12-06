import 'detection_result.dart';

/// Represents a persistent historical meter reading stored in SQLite.
class MeterReading {
  final int? id;
  final String readingString; // Preserves leading zeros like "045218"
  final int rawValue;        // Numeric integer value (45218)
  final String easternArabic; // "٠٤٥٢١٨"
  final int kwhDelta;         // Difference from the immediately preceding reading
  final DateTime timestamp;
  final String? imagePath;
  final double confidence;

  MeterReading({
    this.id,
    required this.readingString,
    required this.rawValue,
    required this.easternArabic,
    required this.kwhDelta,
    required this.timestamp,
    this.imagePath,
    required this.confidence,
  });

  /// Factory constructor to build a reading from raw scanned text
  factory MeterReading.fromScan({
    required String rawText,
    required int kwhDelta,
    required double confidence,
    String? imagePath,
  }) {
    final cleaned = rawText.trim();
    final western = DetectionResult.convertToWestern(cleaned);
    final value = int.tryParse(western) ?? 0;
    final eastern = DetectionResult.convertToEastern(western);

    return MeterReading(
      readingString: western,
      rawValue: value,
      easternArabic: eastern,
      kwhDelta: kwhDelta,
      timestamp: DateTime.now(),
      imagePath: imagePath,
      confidence: confidence,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reading_string': readingString,
      'raw_value': rawValue,
      'eastern_arabic': easternArabic,
      'kwh_delta': kwhDelta,
      'timestamp': timestamp.toIso8601String(),
      'image_path': imagePath,
      'confidence': confidence,
    };
  }

  factory MeterReading.fromMap(Map<String, dynamic> map) {
    return MeterReading(
      id: map['id'] as int?,
      readingString: map['reading_string'] as String? ?? (map['raw_value']?.toString() ?? '0'),
      rawValue: map['raw_value'] as int? ?? 0,
      easternArabic: map['eastern_arabic'] as String? ?? '',
      kwhDelta: map['kwh_delta'] as int? ?? 0,
      timestamp: DateTime.parse(map['timestamp'] as String),
      imagePath: map['image_path'] as String?,
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0.0,
    );
  }

  MeterReading copyWith({
    int? id,
    String? readingString,
    int? rawValue,
    String? easternArabic,
    int? kwhDelta,
    DateTime? timestamp,
    String? imagePath,
    double? confidence,
  }) {
    return MeterReading(
      id: id ?? this.id,
      readingString: readingString ?? this.readingString,
      rawValue: rawValue ?? this.rawValue,
      easternArabic: easternArabic ?? this.easternArabic,
      kwhDelta: kwhDelta ?? this.kwhDelta,
      timestamp: timestamp ?? this.timestamp,
      imagePath: imagePath ?? this.imagePath,
      confidence: confidence ?? this.confidence,
    );
  }

  @override
  String toString() {
    return 'MeterReading(#$id, $readingString kWh, delta: $kwhDelta, time: $timestamp)';
  }
}
