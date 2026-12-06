import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:electricity_consumption_calculator/features/budget/services/egyptian_tariff_solver.dart';
import 'package:electricity_consumption_calculator/features/budget/services/exact_energy_optimizer_service.dart';
import 'package:electricity_consumption_calculator/features/readings/services/reading_ocr_service.dart';

void main() {
  group('ReadingOcrService', () {
    test('converts Western and Eastern Arabic digits accurately', () {
      expect(MeterDigitDetection.convertToEastern('045218'), '٠٤٥٢١٨');
      expect(MeterDigitDetection.convertToWestern('٠٤٥٢١٨'), '045218');
    });

    test('decodes YOLOv8 [1, 14, N] output with NMS and strict LTR sorting', () {
      final service = ReadingOcrService();
      final preprocessed = MeterPreprocessedTensor(
        tensorBuffer: Float32List(0),
        gain: 1.0,
        padX: 0.0,
        padY: 0.0,
        originalWidth: 320,
        originalHeight: 320,
      );

      // Build 3 anchors: digit '8' at x=240, digit '1' at x=60, duplicate '1' at x=62 (lower conf)
      const numAnchors = 3;
      final outputFlat = List<double>.filled(14 * numAnchors, 0.0);

      void setAnchor(int anchor, double cx, double cy, double w, double h, int cls, double conf) {
        outputFlat[0 * numAnchors + anchor] = cx;
        outputFlat[1 * numAnchors + anchor] = cy;
        outputFlat[2 * numAnchors + anchor] = w;
        outputFlat[3 * numAnchors + anchor] = h;
        outputFlat[(4 + cls) * numAnchors + anchor] = conf;
      }

      setAnchor(0, 240, 160, 40, 60, 8, 0.91);
      setAnchor(1, 60, 160, 40, 60, 1, 0.95);
      setAnchor(2, 62, 160, 40, 60, 1, 0.70); // overlapped with anchor 1 -> suppressed by NMS

      final result = service.decodeYoloOutput(
        outputFlat: outputFlat,
        outputShape: [1, 14, numAnchors],
        preprocessed: preprocessed,
      );

      expect(result.detections.length, 2);
      expect(result.readingString, '18');
      expect(result.easternArabic, '١٨');
      expect(result.rawValue, 18);
    });

    test('runs preprocessRgb and fallback recognizeRgbImage cleanly', () async {
      final service = ReadingOcrService();
      final rgbBytes = Uint8List(100 * 40 * 3);
      final result = await service.recognizeRgbImage(
        rgbBytes: rgbBytes,
        originalWidth: 100,
        originalHeight: 40,
      );

      expect(result.isFallback, isTrue);
      expect(result.readingString, '045218');
      expect(result.easternArabic, '٠٤٥٢١٨');
    });
  });

  group('EgyptianTariffSolver & ExactEnergyOptimizerService', () {
    const solver = EgyptianTariffSolver.defaultEgyptianResidential;

    test('computes progressive tariff and inverts budget accurately', () {
      final cost150 = solver.kwhToCost(150);
      expect(cost150, closeTo(150 * 0.95 + 6.0, 0.01));

      final maxKwh = solver.budgetToMaxKwh(cost150);
      expect(maxKwh, closeTo(150.0, 0.05));
    });

    test('ExactEnergyOptimizerService allocates appliances within budget', () async {
      const optimizer = ExactEnergyOptimizerService(tariffConfig: solver);
      final result = await optimizer.optimizeAsync(
        budgetEgp: 600,
        currentMeterKwh: 50,
        baseline: const HouseholdBaselineModel(remainingDaysInMonth: 20),
        appliances: const [
          OptimizerAppliance(
            id: 'ac',
            name: 'AC',
            category: OptimizerApplianceCategory.comfort,
            behavior: OptimizerLoadBehavior.hourly,
            powerWatt: 1500,
            kwhPerUnit: 1.5,
            minUnits: 5,
            maxUnits: 40,
            userRank: 1,
          ),
          OptimizerAppliance(
            id: 'washer',
            name: 'Washer',
            category: OptimizerApplianceCategory.essential,
            behavior: OptimizerLoadBehavior.cycleBased,
            powerWatt: 1000,
            kwhPerUnit: 1.0,
            minUnits: 4,
            maxUnits: 12,
            userRank: 2,
          ),
        ],
        isAutoSmartMode: true,
      );

      expect(result.isDeficit, isFalse);
      expect(result.projectedBillEgp, lessThanOrEqualTo(600.5));
      expect(result.allocations.length, 2);
      expect(result.allocations[1].isMinFulfilled, isTrue);
    });
  });
}
