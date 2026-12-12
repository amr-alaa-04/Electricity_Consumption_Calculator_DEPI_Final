import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:image/image.dart' as img;

import '../../../core/config/env.dart';
import '../data/appliance_presets.dart';
import '../domain/entities/appliance_category.dart';

enum VisualRecognitionSource { aiGemini, offlineMlKit }

/// Structured recognition output returned by [ApplianceVisualRecognitionService].
class VisualRecognitionResult {
  const VisualRecognitionResult({
    required this.isAppliance,
    required this.nameEn,
    required this.nameAr,
    required this.category,
    required this.estimatedWatts,
    required this.recommendedDailyHours,
    required this.notes,
    required this.source,
    this.modelName,
    this.specSource,
    this.voltage,
    this.recommendedDaysPerMonth = 30,
    this.matchedPresetId,
  });

  final bool isAppliance;
  final String nameEn;
  final String nameAr;
  final ApplianceCategory category;
  final double estimatedWatts;
  final double recommendedDailyHours;
  final int recommendedDaysPerMonth;
  final String notes;
  final VisualRecognitionSource source;
  final String? modelName;
  final String? specSource;
  final double? voltage;
  final String? matchedPresetId;

  String localizedName(bool isArabic) => isArabic ? nameAr : nameEn;
}

/// Identifies a physical household appliance from a photo using the Gemini
/// Vision REST API (`gemini-3.5-flash-lite` via `X-goog-api-key`) with standard
/// Dio TLS/HTTPS, and automatic offline ML Kit Image Labeling fallback.
class ApplianceVisualRecognitionService {
  ApplianceVisualRecognitionService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: _aiTimeout,
              receiveTimeout: _aiTimeout,
              sendTimeout: _aiTimeout,
            ),
          );

  static const String _baseUrl = String.fromEnvironment(
    'GEMINI_BASE_URL',
    defaultValue: 'https://generativelanguage.googleapis.com',
  );
  static const String _modelName = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.5-flash-lite',
  );
  static String get _endpoint {
    final normalized = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;
    return '$normalized/v1beta/models/$_modelName:generateContent';
  }

  static const Duration _aiTimeout = Duration(seconds: 90);

  final Dio _dio;
  String? lastErrorReason;

  String get _effectiveApiKey => Env.geminiApiKey.trim();

  void dispose() {
    _dio.close(force: true);
  }

  /// Runs a DNS check and sends a lightweight text-only ping ("Reply OK")
  /// against the Gemini endpoint to verify connectivity and `X-goog-api-key`.
  Future<String> pingGemini() async {
    final apiKey = _effectiveApiKey;
    if (apiKey.isEmpty) {
      return 'Missing GEMINI_API_KEY';
    }
    final dnsError = await _logDnsCheck();
    if (dnsError != null) {
      return dnsError;
    }
    try {
      final stopwatch = Stopwatch()..start();
      final response = await _dio
          .post<Map<String, dynamic>>(
            _endpoint,
            options: Options(
              headers: {
                'Content-Type': 'application/json',
                'X-goog-api-key': apiKey,
              },
            ),
            data: {
              'contents': [
                {
                  'parts': [
                    {'text': 'Reply OK'},
                  ],
                },
              ],
            },
          )
          .timeout(_aiTimeout);
      stopwatch.stop();

      final text = _extractCandidateText(response.data);
      debugPrint(
        '[ApplianceVision] Gemini ping HTTP ${response.statusCode} in '
        '${stopwatch.elapsedMilliseconds}ms: $text',
      );
      if (response.statusCode == 200 && text != null && text.isNotEmpty) {
        return '${text.trim()} (${stopwatch.elapsedMilliseconds}ms)';
      }
      return 'Unexpected response (HTTP ${response.statusCode})';
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final body = e.response?.data;
      final msg = 'HTTP ${status ?? 'network_error'}: ${body ?? e.message}';
      debugPrint('[ApplianceVision] Gemini ping failed -> $msg');
      return msg;
    } on TimeoutException catch (e) {
      final msg = 'Ping timeout after ${_aiTimeout.inSeconds}s: ${e.message ?? ''}';
      debugPrint('[ApplianceVision] $msg');
      return msg;
    } catch (e) {
      debugPrint('[ApplianceVision] Gemini ping error -> $e');
      return e.toString();
    }
  }

  Future<String> testAiConnection() => pingGemini();

  Future<String?> _logDnsCheck() async {
    final host = Uri.tryParse(_baseUrl)?.host;
    if (host == null || host.isEmpty) return null;
    try {
      final addresses = await InternetAddress.lookup(
        host,
      ).timeout(const Duration(seconds: 3));
      final ips = addresses.map((a) => a.address).join(', ');
      debugPrint('[ApplianceVision] DNS $host -> $ips');
      return null;
    } catch (e) {
      final msg = 'DNS lookup failed ($host): $e';
      debugPrint('[ApplianceVision] $msg');
      return msg;
    }
  }

  Future<VisualRecognitionResult?> identifyFromImage(
    String imagePath, {
    CancelToken? cancelToken,
  }) async {
    lastErrorReason = null;
    if (_effectiveApiKey.isNotEmpty) {
      final onlineResult = await _identifyWithGeminiRest(
        imagePath,
        cancelToken: cancelToken,
      );
      if (onlineResult != null) return onlineResult;
      if (cancelToken?.isCancelled ?? false) return null;
    } else {
      lastErrorReason = 'No GEMINI_API_KEY configured';
      debugPrint('[ApplianceVision] $lastErrorReason, using offline ML Kit.');
    }
    return _identifyOfflineMlKit(imagePath);
  }

  Future<VisualRecognitionResult?> _identifyWithGeminiRest(
    String imagePath, {
    CancelToken? cancelToken,
  }) async {
    try {
      final dnsError = await _logDnsCheck();
      if (dnsError != null) {
        lastErrorReason = dnsError;
        return null;
      }

      final rawBytes = await File(imagePath).readAsBytes();
      final (encodedBytes, mimeType) = _compressIfNeeded(rawBytes, imagePath);
      final base64Image = base64Encode(encodedBytes);
      debugPrint(
        '[ApplianceVision] Sending ${encodedBytes.length ~/ 1024} KB to Gemini...',
      );

      const prompt =
          'Identify the household electrical appliance from its external appearance or visible brand/model nameplate. '
          'Identify the exact brand and model number if possible, and look up the official manufacturer datasheet rated power specification (Watts) and voltage for that model rather than a rough category guess. '
          'Estimate realistic Egyptian household daily active usage hours. '
          'Return ONLY valid JSON matching this exact schema: '
          '{"isAppliance": bool, "brand": String, "modelName": String, "nameEn": String, "nameAr": String, "category": String, "estimatedWatts": double, "voltage": double, "recommendedDailyHours": double, "specSource": String, "notes": String}. '
          'Set "specSource" to "Datasheet spec" if matched to a known model datasheet, or "Visual estimate" otherwise. '
          'Allowed category values: cooling, heating, refrigeration, lighting, entertainment, cooking, waterPumps, other.';

      final stopwatch = Stopwatch()..start();
      final response = await _dio
          .post<Map<String, dynamic>>(
            _endpoint,
            cancelToken: cancelToken,
            options: Options(
              headers: {
                'Content-Type': 'application/json',
                'X-goog-api-key': _effectiveApiKey,
              },
            ),
            data: {
              'contents': [
                {
                  'parts': [
                    {'text': prompt},
                    {
                      'inline_data': {
                        'mime_type': mimeType,
                        'data': base64Image,
                      },
                    },
                  ],
                },
              ],
              'generationConfig': {
                'responseMimeType': 'application/json',
                'temperature': 0.2,
              },
            },
          )
          .timeout(_aiTimeout);
      stopwatch.stop();

      debugPrint(
        '[ApplianceVision] Gemini responded ${response.statusCode} in '
        '${stopwatch.elapsedMilliseconds}ms '
        '(${(encodedBytes.length / 1024).toStringAsFixed(1)} KB)',
      );

      final rawText = _extractCandidateText(response.data);
      if (rawText == null || rawText.isEmpty) {
        lastErrorReason = 'Empty Gemini response body';
        debugPrint('[ApplianceVision] $lastErrorReason');
        return null;
      }

      final decoded = jsonDecode(rawText) as Map<String, dynamic>;
      final isAppliance = decoded['isAppliance'] as bool? ?? true;
      if (!isAppliance) {
        return const VisualRecognitionResult(
          isAppliance: false,
          nameEn: '',
          nameAr: '',
          category: ApplianceCategory.other,
          estimatedWatts: 0,
          recommendedDailyHours: 0,
          notes: '',
          source: VisualRecognitionSource.aiGemini,
        );
      }

      final watts =
          (decoded['estimatedWatts'] as num?)?.toDouble() ?? 150.0;
      final voltage = (decoded['voltage'] as num?)?.toDouble() ?? 220.0;
      final hours =
          (decoded['recommendedDailyHours'] as num?)?.toDouble() ?? 4.0;
      final category = _parseCategory(decoded['category'] as String?);
      final brand = (decoded['brand'] as String?)?.trim() ?? '';
      final modelName = (decoded['modelName'] as String?)?.trim() ?? '';
      final fullModel =
          [brand, modelName].where((s) => s.isNotEmpty).join(' ').trim();
      final rawNameEn =
          (decoded['nameEn'] as String?)?.trim() ?? 'Home Appliance';
      final rawNameAr =
          (decoded['nameAr'] as String?)?.trim() ?? 'جهاز منزلي';
      final specSource =
          (decoded['specSource'] as String?)?.trim() ??
          (fullModel.isNotEmpty ? 'Datasheet spec' : 'Visual estimate');

      return VisualRecognitionResult(
        isAppliance: true,
        nameEn: fullModel.isNotEmpty && !rawNameEn.contains(fullModel)
            ? '$fullModel $rawNameEn'
            : rawNameEn,
        nameAr: fullModel.isNotEmpty && !rawNameAr.contains(fullModel)
            ? '$rawNameAr ($fullModel)'
            : rawNameAr,
        category: category,
        estimatedWatts: watts,
        voltage: voltage,
        recommendedDailyHours: hours,
        modelName: fullModel.isNotEmpty ? fullModel : null,
        specSource: specSource,
        notes: (decoded['notes'] as String?)?.trim() ?? '',
        source: VisualRecognitionSource.aiGemini,
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        lastErrorReason = 'Cancelled';
        return null;
      }
      final status = e.response?.statusCode;
      final body = e.response?.data;
      lastErrorReason = 'HTTP ${status ?? 'network'}: ${body ?? e.message}';
      debugPrint(
        '[ApplianceVision] Gemini REST failed ($lastErrorReason) -> falling back to ML Kit',
      );
      return null;
    } on TimeoutException catch (e) {
      lastErrorReason = 'Timeout after ${_aiTimeout.inSeconds}s: ${e.message ?? ''}';
      debugPrint(
        '[ApplianceVision] $lastErrorReason -> falling back to ML Kit',
      );
      return null;
    } catch (e) {
      lastErrorReason = 'Parse/Unexpected error: $e';
      debugPrint(
        '[ApplianceVision] $lastErrorReason -> falling back to ML Kit',
      );
      return null;
    }
  }

  String? _extractCandidateText(Map<String, dynamic>? data) {
    if (data == null) return null;
    final candidates = data['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) return null;
    final content = candidates.first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    if (parts == null || parts.isEmpty) return null;
    return parts.first['text'] as String?;
  }

  Future<VisualRecognitionResult?> _identifyOfflineMlKit(
    String imagePath,
  ) async {
    ImageLabeler? labeler;
    try {
      labeler = ImageLabeler(
        options: ImageLabelerOptions(confidenceThreshold: 0.45),
      );
      final inputImage = InputImage.fromFilePath(imagePath);
      final labels = await labeler.processImage(inputImage);
      for (final label in labels) {
        final preset = AppliancePresets.matchFromLabel(label.label);
        if (preset != null) {
          return VisualRecognitionResult(
            isAppliance: true,
            nameEn: preset.nameEn,
            nameAr: preset.nameAr,
            category: preset.category,
            estimatedWatts: preset.defaultPowerWatts,
            recommendedDailyHours: preset.defaultDailyHours,
            recommendedDaysPerMonth: preset.defaultDaysPerMonth,
            notes:
                'Matched "${label.label}" (${(label.confidence * 100).round()}%)',
            source: VisualRecognitionSource.offlineMlKit,
            matchedPresetId: preset.id,
          );
        }
      }
      return null;
    } catch (e) {
      debugPrint('[ApplianceVision] Offline ML Kit error -> $e');
      return null;
    } finally {
      await labeler?.close();
    }
  }

  static ApplianceCategory _parseCategory(String? raw) {
    final normalized = raw?.trim().toLowerCase() ?? '';
    for (final value in ApplianceCategory.values) {
      if (value.name.toLowerCase() == normalized) return value;
    }
    return ApplianceCategory.other;
  }

  static (Uint8List, String) _compressIfNeeded(
    Uint8List rawBytes,
    String imagePath,
  ) {
    if (rawBytes.length <= 70 * 1024) {
      return (rawBytes, _mimeTypeForPath(imagePath));
    }
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      return (rawBytes, _mimeTypeForPath(imagePath));
    }
    final resized = decoded.width > 512 || decoded.height > 512
        ? img.copyResize(
            decoded,
            width: decoded.width >= decoded.height ? 512 : null,
            height: decoded.height > decoded.width ? 512 : null,
          )
        : decoded;
    final jpgBytes = Uint8List.fromList(img.encodeJpg(resized, quality: 65));
    return (jpgBytes, 'image/jpeg');
  }

  static String _mimeTypeForPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }
}
