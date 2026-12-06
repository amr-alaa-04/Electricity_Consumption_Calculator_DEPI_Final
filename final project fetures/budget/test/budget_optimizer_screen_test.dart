import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:budget/features/budget_optimizer/data/appliance_repository.dart';
import 'package:budget/features/budget_optimizer/data/local_storage_service.dart';
import 'package:budget/features/budget_optimizer/domain/exact_energy_optimizer.dart';
import 'package:budget/features/budget_optimizer/domain/models/appliance.dart';
import 'package:budget/features/budget_optimizer/domain/models/household_baseline.dart';
import 'package:budget/features/budget_optimizer/presentation/budget_optimizer_screen.dart';
import 'package:budget/features/budget_optimizer/presentation/widgets/add_appliance_sheet.dart';
import 'package:budget/features/budget_optimizer/presentation/widgets/baseline_setup_card.dart';
import 'package:budget/features/budget_optimizer/presentation/widgets/budget_summary_banner.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalStorageService localStore;
  late ApplianceRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    localStore = LocalStorageService(prefs);
    repository = ApplianceRepository(localStore: localStore);
  });

  group('BudgetSummaryBanner Widget Tests', () {
    testWidgets('Renders normal budget metrics correctly', (tester) async {
      const optimizer = ExactEnergyOptimizer();
      final result = optimizer.optimize(
        budgetEgp: 300.0,
        currentMeterKwh: 0.0,
        baseline: const HouseholdBaseline(),
        appliances: [
          ControllableAppliance.create(
            id: 'ac',
            name: 'تكييف',
            category: ApplianceCategory.comfort,
            behavior: LoadBehavior.hourly,
            powerWatt: 1000,
            maxUnits: 60,
          ),
        ],
        isAutoSmartMode: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BudgetSummaryBanner(result: result),
          ),
        ),
      );

      expect(find.text('ملخص رصيد الطاقة الذكي'), findsOneWidget);
      expect(find.text('توزيع ذكي متزن'), findsOneWidget);
      expect(find.text('إجمالي الميزانية'), findsOneWidget);
      expect(find.text('محجوز للأساسيات'), findsOneWidget);
      expect(find.text('المتاح للأجهزة'), findsOneWidget);
      expect(find.text('تنبيه: عجز في الميزانية!'), findsNothing);
    });

    testWidgets('Renders deficit banner when budget is insufficient', (tester) async {
      const optimizer = ExactEnergyOptimizer();
      final deficitResult = optimizer.optimize(
        budgetEgp: 15.0, // Insufficient for default baseline (~98 kWh)
        currentMeterKwh: 0.0,
        baseline: const HouseholdBaseline(),
        appliances: [],
        isAutoSmartMode: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BudgetSummaryBanner(result: deficitResult),
          ),
        ),
      );

      expect(find.text('تنبيه: عجز في الميزانية!'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });
  });

  group('BaselineSetupCard Widget Tests', () {
    testWidgets('Renders baseline setup and expands details', (tester) async {
      HouseholdBaseline currentBaseline = const HouseholdBaseline(fridgesCount: 1);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BaselineSetupCard(
              baseline: currentBaseline,
              onBaselineChanged: (b) => currentBaseline = b,
            ),
          ),
        ),
      );

      expect(find.text('الأحمال الثابتة والأساسية'), findsOneWidget);

      // Tap expand button
      await tester.tap(find.byTooltip('تعديل الأحمال الأساسية'));
      await tester.pumpAndSettle();

      expect(find.text('الثلاجات والديب فريزر'), findsOneWidget);
      expect(find.text('المصابيح النشطة (LED)'), findsOneWidget);
      expect(find.text('راوتر الإنترنت المنزلي'), findsOneWidget);
      expect(find.text('شواحن الهواتف المحمولة'), findsOneWidget);
      expect(find.text('أجهزة اللابتوب'), findsOneWidget);
    });
  });

  group('AddApplianceSheet Widget Tests', () {
    testWidgets('Shows all 3 input method tabs and catalog list', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () {
                  AddApplianceSheet.show(
                    ctx,
                    repository: repository,
                    onApplianceAdded: (_) {},
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      // Open sheet
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Check 3 tabs
      expect(find.text('الكتالوج والنماذج'), findsOneWidget);
      expect(find.text('مسح الملصق/الكاميرا'), findsOneWidget);
      expect(find.text('إدخال يدوي'), findsOneWidget);

      // Switch to manual tab
      await tester.tap(find.text('إدخال يدوي'));
      await tester.pumpAndSettle();

      expect(find.text('اسم الجهاز *'), findsOneWidget);
      expect(find.text('القدرة (واط) *'), findsOneWidget);
    });
  });

  group('BudgetOptimizerScreen Full Integration Tests', () {
    testWidgets('Renders dashboard, loads default appliances, and toggles Smart Auto mode', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BudgetOptimizerScreen(repository: repository),
        ),
      );

      await tester.pumpAndSettle();

      // Check title and key UI elements
      expect(find.text('الميزانية الذكية وتوزيع الطاقة'), findsOneWidget);
      expect(find.text('ملخص رصيد الطاقة الذكي'), findsOneWidget);
      expect(find.text('التوزيع الذكي التلقائي'), findsOneWidget);

      // Check toggle switch
      final switchFinder = find.byType(Switch);
      expect(switchFinder, findsOneWidget);

      // Toggle switch to Manual Priority Mode
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      // Check subtitle switched to manual mode description
      expect(find.text('معطل: رتّب الأجهزة بالسحب والإفلات لتحديد الأولوية'), findsOneWidget);
    });
  });
}
