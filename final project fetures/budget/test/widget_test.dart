import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:budget/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App launches and renders Smart Budget Optimizer screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('الميزانية الذكية وتوزيع الطاقة'), findsOneWidget);
    expect(find.text('ملخص رصيد الطاقة الذكي'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
