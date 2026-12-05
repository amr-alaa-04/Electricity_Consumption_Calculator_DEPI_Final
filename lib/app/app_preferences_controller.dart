import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      debugPrint('[THEME_DIAG] storage read key=$_themeKey value=${themeValue ?? 'null'}');
      final localeValue = await storage.read(_localeKey);
      return AppPreferences(
        themeMode: _parseThemeMode(themeValue) ?? ThemeMode.light,
        locale: _parseLocale(localeValue),
      );
    } catch (error) {
      debugPrint('[THEME_DIAG] storage read failed; using default preferences error=$error');
      return const AppPreferences();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final previous = state.requireValue;
    state = AsyncData(previous.copyWith(themeMode: mode));
    try {
      await ref.read(keyValueStoreProvider).write(_themeKey, mode.name);
    } catch (_) {
      // Keep the current choice for this session if secure storage is unavailable.
    }
  }

  Future<void> setLocale(Locale locale) async {
    final previous = state.requireValue;
    state = AsyncData(previous.copyWith(locale: locale));
    try {
      await ref.read(keyValueStoreProvider).write(_localeKey, _localeCode(locale));
    } catch (_) {
      // Keep the current choice for this session if secure storage is unavailable.
    }
  }

  static ThemeMode? _parseThemeMode(String? value) => switch (value) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    'system' => ThemeMode.system,
    _ => null,
  };

  static Locale? _parseLocale(String? value) => switch (value) {
    'ar_EG' => const Locale('ar', 'EG'),
    'en_US' => const Locale('en', 'US'),
    _ => null,
  };

  static String _localeCode(Locale locale) => '${locale.languageCode}_${locale.countryCode ?? ''}';
}
