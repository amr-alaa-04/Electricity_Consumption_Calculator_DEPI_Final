import 'package:electricity_consumption_calculator/core/storage/key_value_store.dart';
import 'package:electricity_consumption_calculator/core/storage/secure_key_value_store.dart';
import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';
import 'package:electricity_consumption_calculator/core/theme/app_colors.dart';
import 'package:electricity_consumption_calculator/features/settings/presentation/settings_screen.dart';
import 'package:electricity_consumption_calculator/l10n/generated/app_localizations.dart';
import 'package:electricity_consumption_calculator/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('appearance choices update the root app theme', (tester) async {
    final store = _MemoryStore();
    await _launchSettings(tester, store);
    expect(_activeBackground(tester), AppColors.background);

    await _selectTheme(tester, 'dark');
    expect(_activeBrightness(tester), Brightness.dark);
    expect(_activeBackground(tester), AppColorPalette.dark.background);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await _selectTheme(tester, 'system');
    expect(_activeBrightness(tester), Brightness.dark);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(_activeBrightness(tester), Brightness.light);
    expect(_activeBackground(tester), AppColors.background);

    await _selectTheme(tester, 'light');
    expect(_activeBrightness(tester), Brightness.light);
    expect(store.values['app.themeMode'], 'light');
  });

  testWidgets('language choice updates the app locale and text direction', (
    tester,
  ) async {
    final store = _MemoryStore()..values['app.locale'] = 'ar_EG';
    final router = await _launchSettings(tester, store);
    expect(_direction(tester), TextDirection.rtl);

    await tester.ensureVisible(find.byKey(const ValueKey('settings-language-selector')));
    final language = AppLocalizations.of(
      tester.element(find.byType(SettingsScreen)),
    )!;
    await tester.tap(find.byKey(const ValueKey('settings-language-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(language.settingsLanguageEnglishUs).last);
    await tester.pumpAndSettle();

    expect(_direction(tester), TextDirection.ltr);
    expect(store.values['app.locale'], 'en_US');
    expect(
      find.text(AppLocalizations.of(tester.element(find.byType(SettingsScreen)))!.settingsTitle),
      findsWidgets,
    );
    expect(router.routeInformationProvider.value.uri.path, '/settings');
  });
}

Future<GoRouter> _launchSettings(WidgetTester tester, _MemoryStore store) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [keyValueStoreProvider.overrideWithValue(store)],
      child: const MyApp(),
    ),
  );
  await tester.pumpAndSettle();
  final router = GoRouter.of(
    tester.element(find.byKey(const ValueKey('onboarding-next'))),
  );
  router.go('/settings');
  await tester.pumpAndSettle();
  return router;
}

Future<void> _selectTheme(WidgetTester tester, String selection) async {
  final option = find.byKey(ValueKey('settings-appearance-$selection'));
  await tester.ensureVisible(option);
  await tester.tap(option);
  await tester.pumpAndSettle();
}

Brightness _activeBrightness(WidgetTester tester) => Theme.of(
  tester.element(find.byKey(const ValueKey('settings-screen'))),
).brightness;

Color _activeBackground(WidgetTester tester) => AppColorPalette.of(
  tester.element(find.byKey(const ValueKey('settings-screen'))),
).background;

TextDirection _direction(WidgetTester tester) => Directionality.of(
  tester.element(find.byKey(const ValueKey('settings-screen'))),
);

final class _MemoryStore implements KeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}
