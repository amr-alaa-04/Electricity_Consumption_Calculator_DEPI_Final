import 'package:electricity_consumption_calculator/features/home/presentation/main_home_screen.dart';
import 'package:electricity_consumption_calculator/features/readings/presentation/widgets/manual_reading_input.dart';
import 'package:electricity_consumption_calculator/features/readings/presentation/widgets/reading_input_methods.dart';
import 'package:electricity_consumption_calculator/features/readings/presentation/widgets/reading_scanner_viewfinder.dart';
import 'package:electricity_consumption_calculator/features/readings/presentation/widgets/reading_voice_input.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';
import 'package:electricity_consumption_calculator/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const _speechChannel = MethodChannel('plugin.csdcorp.com/speech_to_text');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  testWidgets('Home reading shortcuts open Screen 14 with the requested method', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    messenger.setMockMethodCallHandler(_speechChannel, (call) async {
      switch (call.method) {
        case 'initialize':
        case 'has_permission':
        case 'listen':
          return true;
        case 'locales':
          return const ['ar-EG:Arabic (Egypt)', 'en-US:English'];
        case 'stop':
        case 'cancel':
          return null;
        default:
          throw MissingPluginException('Unexpected speech method ${call.method}');
      }
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_speechChannel, null));

    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();
    final router = GoRouter.of(
      tester.element(find.byKey(const ValueKey('onboarding-next'))),
    );
    router.go('/main-home');
    await tester.pumpAndSettle();

    var l10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('main-home-screen'))),
    )!;
    await _tapHomeAction(tester, l10n.homeActionRecordReading);
    _expectInputMethod(tester, router, 'manual', ReadingInputMethod.manual);
    expect(find.byType(ManualReadingInput), findsOneWidget);
    await _returnHome(tester);

    l10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('main-home-screen'))),
    )!;
    await _tapHomeAction(tester, l10n.homeActionScanMeter);
    _expectInputMethod(tester, router, 'ocr', ReadingInputMethod.camera);
    expect(find.byType(ReadingScannerViewfinder), findsOneWidget);
    await _returnHome(tester);

    l10n = AppLocalizations.of(
      tester.element(find.byKey(const ValueKey('main-home-screen'))),
    )!;
    await _tapHomeAction(tester, l10n.homeActionVoiceEntry);
    _expectInputMethod(tester, router, 'voice', ReadingInputMethod.voice);
    expect(find.byType(ReadingVoiceInput), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _expectInputMethod(
  WidgetTester tester,
  GoRouter router,
  String routeMethod,
  ReadingInputMethod method,
) {
  expect(router.state.uri.path, '/readings');
  expect(router.state.uri.queryParameters['method'], routeMethod);
  expect(
    tester.widget<ReadingInputMethods>(find.byType(ReadingInputMethods)).selectedMethod,
    method,
  );
}

Future<void> _tapHomeAction(WidgetTester tester, String label) async {
  final action = find.text(label);
  await tester.ensureVisible(action);
  await tester.tap(action);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _returnHome(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('readings-header-back')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  expect(find.byType(MainHomeScreen), findsOneWidget);
}
