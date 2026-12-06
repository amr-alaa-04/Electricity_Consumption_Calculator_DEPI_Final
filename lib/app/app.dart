import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../l10n/generated/app_localizations.dart';
import 'app_router.dart';
import 'app_preferences_controller.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferenceState = ref.watch(appPreferencesProvider);
    final preferences = preferenceState.asData?.value;
    if (preferenceState.isLoading) {
      debugPrint('[THEME_DIAG] appPreferencesProvider state=Loading');
    } else if (preferenceState.hasError) {
      debugPrint('[THEME_DIAG] appPreferencesProvider state=Error error=${preferenceState.error}');
    } else if (preferences != null) {
      debugPrint(
        '[THEME_DIAG] appPreferencesProvider state=Data themeMode=${preferences.themeMode.name} locale=${preferences.locale ?? 'null'}',
      );
    }
    final selectedThemeMode = preferences?.themeMode ?? ThemeMode.light;
    debugPrint(
      '[THEME_DIAG] root MaterialApp themeMode=${selectedThemeMode.name} darkThemeSelected=${selectedThemeMode == ThemeMode.dark}',
    );
    return MaterialApp.router(
      title: 'Joule',
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: selectedThemeMode,
      locale: preferences?.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
