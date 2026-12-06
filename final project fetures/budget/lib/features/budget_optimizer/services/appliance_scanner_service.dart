import 'package:flutter/foundation.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../data/appliance_repository.dart';
import '../domain/models/appliance.dart';

/// Structured outcome of smart camera nameplate and image scan.
class ApplianceScanResult {
  final double? detectedWattage;
  final String? detectedBrand;
  final String? detectedModelCode;
  final ApplianceCategory? detectedCategory;
  final LoadBehavior? suggestedBehavior;
  final String? suggestedName;
  final List<String> rawLabels;
  final ControllableAppliance? matchedCatalogItem;
  final String rawExtractedText;

  const ApplianceScanResult({
    this.detectedWattage,
    this.detectedBrand,
    this.detectedModelCode,
    this.detectedCategory,
    this.suggestedBehavior,
    this.suggestedName,
    this.rawLabels = const [],
    this.matchedCatalogItem,
    this.rawExtractedText = '',
  });
}

/// Smart Camera Detection Service running parallel ML Kit Text Recognition and Image Labeling.
class ApplianceScannerService {
  final ApplianceRepository? repository;
  TextRecognizer? _textRecognizer;
  ImageLabeler? _imageLabeler;

  ApplianceScannerService({this.repository});

  TextRecognizer get textRecognizer =>
      _textRecognizer ??= TextRecognizer(script: TextRecognitionScript.latin);

  ImageLabeler get imageLabeler => _imageLabeler ??= ImageLabeler(
        options: ImageLabelerOptions(confidenceThreshold: 0.45),
      );

  /// Standard known Egyptian and international appliance brands for nameplate text matching.
  static const List<String> _knownBrands = [
    'Sharp',
    'Carrier',
    'LG',
    'Samsung',
    'Tornado',
    'Fresh',
    'Toshiba',
    'Zanussi',
    'Beko',
    'Bosch',
    'Philips',
    'Ariston',
    'Olympic',
    'Olympic Electric',
    'Daikin',
    'Midea',
    'Gree',
    'Braun',
    'Kenwood',
    'Tefal',
    'Mienta',
    'Black & Decker',
    'Panasonic',
    'DeLonghi',
    'Nespresso',
  ];

  /// Nameplate wattage regular expression matching values like:
  /// "1500 W", "2.2 kW", "800 Watt", "1,200W", "65w"
  static final RegExp _wattageRegex = RegExp(
    r'(\d+(?:[\.,]\d+)?)\s*(kW|kw|KW|W|w|Watt|watt|WATT)\b',
  );

  /// Model code regex matching common format: e.g. "AH-A12UCE", "WF-700", "MS-23K3513", "F4R3TYG6P"
  static final RegExp _modelCodeRegex = RegExp(
    r'\b([A-Z0-9]{2,}[-_][A-Z0-9]{2,}(?:[-_][A-Z0-9]+)?)\b',
  );

  /// Processes an image from [imagePath] using parallel ML Kit detectors.
  Future<ApplianceScanResult> scanApplianceImage(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);

    RecognizedText? recognizedText;
    List<ImageLabel>? labels;

    // Run both detectors in parallel for high responsiveness
    try {
      final results = await Future.wait([
        textRecognizer.processImage(inputImage),
        imageLabeler.processImage(inputImage),
      ]);
      recognizedText = results[0] as RecognizedText;
      labels = results[1] as List<ImageLabel>;
    } catch (e) {
      debugPrint('ML Kit recognition warning (platform or fallback): $e');
    }

    final rawText = recognizedText?.text ?? '';
    final extractedLabels = labels?.map((l) => l.label).toList() ?? [];

    // 1. Extract Wattage
    final wattage = extractWattageFromText(rawText);

    // 2. Extract Brand
    final brand = extractBrandFromText(rawText);

    // 3. Extract Model Code
    final modelCode = extractModelCodeFromText(rawText);

    // 4. Infer Category, Behavior & Suggested Name from Labels and Text
    final categoryInfo = inferCategoryAndBehavior(
      labels: extractedLabels,
      rawText: rawText,
    );

    // 5. Query Repository to see if we can auto-match an exact catalog item
    ControllableAppliance? catalogMatch;
    if (repository != null) {
      final queryCandidates = [
        ?modelCode,
        if (brand != null && categoryInfo.name != null)
          '${categoryInfo.name} $brand',
        ?brand,
      ];

      for (final q in queryCandidates) {
        final matches = await repository!.searchCatalog(q);
        if (matches.isNotEmpty) {
          catalogMatch = matches.first;
          break;
        }
      }
    }

    return ApplianceScanResult(
      detectedWattage: wattage ?? catalogMatch?.powerWatt,
      detectedBrand: brand ?? catalogMatch?.brand,
      detectedModelCode: modelCode ?? catalogMatch?.modelCode,
      detectedCategory: catalogMatch?.category ?? categoryInfo.category,
      suggestedBehavior: catalogMatch?.behavior ?? categoryInfo.behavior,
      suggestedName: catalogMatch?.name ?? categoryInfo.name,
      rawLabels: extractedLabels,
      matchedCatalogItem: catalogMatch,
      rawExtractedText: rawText,
    );
  }

  /// Extracts exact wattage in Watts (W) using regular expression parsing.
  static double? extractWattageFromText(String text) {
    if (text.isEmpty) return null;

    final matches = _wattageRegex.allMatches(text);
    for (final match in matches) {
      String? rawNumber = match.group(1);
      final unitStr = match.group(2)?.toLowerCase();

      if (rawNumber != null && unitStr != null) {
        // Distinguish thousands separator (1,200 W) vs decimal comma (2,2 kW)
        if (rawNumber.contains(',')) {
          final parts = rawNumber.split(',');
          if (parts.length == 2 && parts[1].length == 3 && unitStr != 'kw') {
            // Thousands separator, e.g. 1,200 W
            rawNumber = parts[0] + parts[1];
          } else {
            // Decimal separator, e.g. 2,2 kW or 1,5 kW
            rawNumber = rawNumber.replaceAll(',', '.');
          }
        }

        final val = double.tryParse(rawNumber);
        if (val != null && val > 0) {
          if (unitStr == 'kw') {
            return val * 1000.0;
          } else {
            return val;
          }
        }
      }
    }
    return null;
  }

  /// Finds brand from recognized nameplate text.
  static String? extractBrandFromText(String text) {
    if (text.isEmpty) return null;
    final lower = text.toLowerCase();

    for (final b in _knownBrands) {
      if (lower.contains(b.toLowerCase())) {
        return b;
      }
    }
    return null;
  }

  /// Extracts alphanumeric model code from nameplate sticker text.
  static String? extractModelCodeFromText(String text) {
    if (text.isEmpty) return null;
    final match = _modelCodeRegex.firstMatch(text);
    return match?.group(1);
  }

  /// Infers appliance category and behavior based on image labels and OCR text keywords.
  static ({
    ApplianceCategory? category,
    LoadBehavior? behavior,
    String? name,
  }) inferCategoryAndBehavior({
    required List<String> labels,
    required String rawText,
  }) {
    final combined = '${labels.join(' ')} $rawText'.toLowerCase();

    if (combined.contains('air conditioner') ||
        combined.contains('cooling') ||
        combined.contains('split') ||
        combined.contains('hvac') ||
        combined.contains('تكييف')) {
      return (
        category: ApplianceCategory.comfort,
        behavior: LoadBehavior.hourly,
        name: 'تكييف هواء',
      );
    }

    if (combined.contains('washing machine') ||
        combined.contains('washer') ||
        combined.contains('laundry') ||
        combined.contains('غسالة')) {
      return (
        category: ApplianceCategory.comfort,
        behavior: LoadBehavior.cycleBased,
        name: 'غسالة ملابس',
      );
    }

    if (combined.contains('dishwasher') || combined.contains('غسالة أطباق')) {
      return (
        category: ApplianceCategory.comfort,
        behavior: LoadBehavior.cycleBased,
        name: 'غسالة أطباق',
      );
    }

    if (combined.contains('water heater') ||
        combined.contains('boiler') ||
        combined.contains('سخان')) {
      return (
        category: ApplianceCategory.essential,
        behavior: LoadBehavior.hourly,
        name: 'سخان مياه كهربائي',
      );
    }

    if (combined.contains('television') ||
        combined.contains('tv') ||
        combined.contains('display') ||
        combined.contains('screen') ||
        combined.contains('شاشة')) {
      return (
        category: ApplianceCategory.leisure,
        behavior: LoadBehavior.hourly,
        name: 'شاشة تلفزيون',
      );
    }

    if (combined.contains('microwave') || combined.contains('ميكروويف')) {
      return (
        category: ApplianceCategory.leisure,
        behavior: LoadBehavior.cycleBased,
        name: 'ميكروويف',
      );
    }

    if (combined.contains('kettle') ||
        combined.contains('teapot') ||
        combined.contains('غلاية') ||
        combined.contains('كاتيل')) {
      return (
        category: ApplianceCategory.leisure,
        behavior: LoadBehavior.cycleBased,
        name: 'غلاية مياه كهربائية (كاتيل)',
      );
    }

    if (combined.contains('iron') ||
        combined.contains('clothes iron') ||
        combined.contains('مكواة')) {
      return (
        category: ApplianceCategory.essential,
        behavior: LoadBehavior.hourly,
        name: 'مكواة ملابس',
      );
    }

    if (combined.contains('fan') ||
        combined.contains('mechanical fan') ||
        combined.contains('مروحة')) {
      return (
        category: ApplianceCategory.essential,
        behavior: LoadBehavior.hourly,
        name: 'مروحة كهربائية',
      );
    }

    if (combined.contains('oven') || combined.contains('فرن')) {
      return (
        category: ApplianceCategory.essential,
        behavior: LoadBehavior.hourly,
        name: 'فرن كهربائي',
      );
    }

    return (
      category: ApplianceCategory.comfort,
      behavior: LoadBehavior.hourly,
      name: null,
    );
  }

  void dispose() {
    _textRecognizer?.close();
    _imageLabeler?.close();
  }
}
