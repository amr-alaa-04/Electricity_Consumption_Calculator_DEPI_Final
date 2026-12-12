import 'package:flutter/material.dart';

/// Global display preferences selected by the user.
@immutable
final class AppPreferences {
  const AppPreferences({this.themeMode = ThemeMode.light, this.locale});

  final ThemeMode themeMode;
  final Locale? locale;

  AppPreferences copyWith({ThemeMode? themeMode, Locale? locale}) =>
      AppPreferences(themeMode: themeMode ?? this.themeMode, locale: locale ?? this.locale);
}
