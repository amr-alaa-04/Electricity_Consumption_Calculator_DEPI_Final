import 'package:electricity_consumption_calculator/app/app_preferences_controller.dart';
import 'package:electricity_consumption_calculator/core/storage/key_value_store.dart';
import 'package:electricity_consumption_calculator/core/storage/secure_key_value_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('restores persisted theme and locale preferences', () async {
    final store = _MemoryStore()
      ..values['app.themeMode'] = 'dark'
      ..values['app.locale'] = 'en_US';
    final container = ProviderContainer(
      overrides: [keyValueStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    final preferences = await container.read(appPreferencesProvider.future);

    expect(preferences.themeMode, ThemeMode.dark);
    expect(preferences.locale, const Locale('en', 'US'));
  });

  test('uses safe defaults for missing or invalid saved values', () async {
    final store = _MemoryStore()
      ..values['app.themeMode'] = 'unknown'
      ..values['app.locale'] = 'fr_FR';
    final container = ProviderContainer(
      overrides: [keyValueStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    final preferences = await container.read(appPreferencesProvider.future);

    expect(preferences.themeMode, ThemeMode.light);
    expect(preferences.locale, isNull);
  });

  test('theme and locale changes update state and persist', () async {
    final store = _MemoryStore();
    final container = ProviderContainer(
      overrides: [keyValueStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    final controller = container.read(appPreferencesProvider.notifier);
    await container.read(appPreferencesProvider.future);

    await controller.setThemeMode(ThemeMode.system);
    await controller.setLocale(const Locale('ar', 'EG'));

    expect(container.read(appPreferencesProvider).value?.themeMode, ThemeMode.system);
    expect(container.read(appPreferencesProvider).value?.locale, const Locale('ar', 'EG'));
    expect(store.values['app.themeMode'], 'system');
    expect(store.values['app.locale'], 'ar_EG');
  });
}

final class _MemoryStore implements KeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}
