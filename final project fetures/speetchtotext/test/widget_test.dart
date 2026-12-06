import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speetchtotext/main.dart';

void main() {
  testWidgets('SpeechScreen UI renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Verify AppBar title
    expect(find.text('Speech to Text'), findsOneWidget);

    // Verify TextFormField exists
    expect(find.byType(TextFormField), findsOneWidget);

    // Verify loading indicator is shown initially during permission request
    expect(
      find.byType(CircularProgressIndicator),
      findsOneWidget,
    );
  });
}
