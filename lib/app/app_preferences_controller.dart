import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/logging/app_logger.dart';
import '../core/storage/secure_key_value_store.dart';
import 'app_preferences.dart';

final appPreferencesProvider = AsyncNotifierProvider<AppPreferencesController, AppPreferences>(
  AppPreferencesController.new,
);

final class AppPreferencesController extends AsyncNotifier<AppPreferences> {
  static const _themeKey = 'app.themeMode';
  static const _localeKey = 'app.locale';

  @override
  Future<AppPreferences> build() async {
    final storage = ref.read(keyValueStoreProvider);
    try {
      final themeValue = await storage.read(_themeKey);
      final localeValue = await storage.read(_localeKey);
      return AppPreferences(
        themeMode: _parseThemeMode(themeValue) ?? ThemeMode.light,
        locale: _parseLocale(localeValue),
      );
    } catch (error, stackTrace) {
      appLogger.error(
        'Failed to read display preferences; falling back to defaults',
        error: error,
        stackTrace: stackTrace,
      );
      return const AppPreferences();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final previous = state.asData?.value ?? const AppPreferences();
    state = AsyncData(previous.copyWith(themeMode: mode));
    try {
      await ref.read(keyValueStoreProvider).write(_themeKey, mode.name);
    } catch (error, stackTrace) {
      appLogger.error(
        'Failed to persist theme mode preference',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> setLocale(Locale locale) async {
    final previous = state.asData?.value ?? const AppPreferences();
    state = AsyncData(previous.copyWith(locale: locale));
    try {
      await ref.read(keyValueStoreProvider).write(_localeKey, _localeCode(locale));
    } catch (error, stackTrace) {
      appLogger.error(
        'Failed to persist locale preference',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  static ThemeMode? _parseThemeMode(String? value) => switch (value) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    'system' => ThemeMode.system,
    _ => null,
  };

  static Locale? _parseLocale(String? value) {
    if (value == null || value.isEmpty) return null;
    final normalized = value.trim().replaceAll('-', '_').toLowerCase();
    if (normalized == 'ar_eg' || normalized == 'ar') {
      return const Locale('ar', 'EG');
    }
    if (normalized == 'en_us' || normalized == 'en') {
      return const Locale('en', 'US');
    }
    return null;
  }

  static String _localeCode(Locale locale) => '${locale.languageCode}_${locale.countryCode ?? ''}';
}
