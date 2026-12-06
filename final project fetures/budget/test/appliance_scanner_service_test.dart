import 'package:flutter_test/flutter_test.dart';
import 'package:budget/features/budget_optimizer/domain/models/appliance.dart';
import 'package:budget/features/budget_optimizer/services/appliance_scanner_service.dart';

void main() {
  group('ApplianceScannerService Regex & Extraction Tests', () {
    test('Extracts Wattage accurately in various formats', () {
      // 1500 W
      expect(
        ApplianceScannerService.extractWattageFromText('Sharp Model AC 220V 1500 W 50Hz'),
        equals(1500.0),
      );

      // 2.2 kW -> 2200 W
      expect(
        ApplianceScannerService.extractWattageFromText('Rated Power: 2.2 kW, IPX4'),
        equals(2200.0),
      );

      // 1,200W with comma
      expect(
        ApplianceScannerService.extractWattageFromText('POWER: 1,200Watt'),
        equals(1200.0),
      );

      // 65w lowercase
      expect(
        ApplianceScannerService.extractWattageFromText('Toshiba Stand Fan 65w 220V'),
        equals(65.0),
      );
    });

    test('Extracts brand from text', () {
      expect(
        ApplianceScannerService.extractBrandFromText('LG Inverter Direct Drive 8kg'),
        equals('LG'),
      );
      expect(
        ApplianceScannerService.extractBrandFromText('Olympic Electric Water Heater 50L'),
        equals('Olympic'),
      );
      expect(
        ApplianceScannerService.extractBrandFromText('Tornado Electric Kettle'),
        equals('Tornado'),
      );
    });

    test('Extracts model code correctly', () {
      expect(
        ApplianceScannerService.extractModelCodeFromText('MODEL: AH-A12UCE NO: 994827'),
        equals('AH-A12UCE'),
      );
    });

    test('Infers category and behavior from keywords and image labels', () {
      final acInfo = ApplianceScannerService.inferCategoryAndBehavior(
        labels: ['Air conditioner', 'Cooling system'],
        rawText: 'Carrier Split',
      );
      expect(acInfo.category, equals(ApplianceCategory.comfort));
      expect(acInfo.behavior, equals(LoadBehavior.hourly));

      final washerInfo = ApplianceScannerService.inferCategoryAndBehavior(
        labels: ['Major appliance', 'Washing machine'],
        rawText: 'Zanussi 7kg',
      );
      expect(washerInfo.category, equals(ApplianceCategory.comfort));
      expect(washerInfo.behavior, equals(LoadBehavior.cycleBased));

      final heaterInfo = ApplianceScannerService.inferCategoryAndBehavior(
        labels: ['Home appliance'],
        rawText: 'سخان مياه كهربائي 50 لتر',
      );
      expect(heaterInfo.category, equals(ApplianceCategory.essential));
      expect(heaterInfo.behavior, equals(LoadBehavior.hourly));
    });
  });
}
