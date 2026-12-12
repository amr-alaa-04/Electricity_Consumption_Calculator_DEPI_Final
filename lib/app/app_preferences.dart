import 'package:flutter/material.dart';

/// Global display preferences selected by the user.
@immutable
final class AppPreferences {
  const AppPreferences({this.themeMode = ThemeMode.light, this.locale});

  final ThemeMode themeMode;
  final Locale? locale;

  AppPreferences copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool clearLocale = false,
  }) => AppPreferences(
    themeMode: themeMode ?? this.themeMode,
    locale: clearLocale ? null : (locale ?? this.locale),
  );
}
