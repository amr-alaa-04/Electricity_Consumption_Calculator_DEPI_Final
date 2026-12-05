import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';

import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../settings_providers.dart';
import '../../../app/app_preferences_controller.dart';
import 'settings_control_selection.dart';
import 'widgets/settings_about_section.dart';
import 'widgets/settings_account_actions_section.dart';
import 'widgets/settings_account_preferences_section.dart';
import 'widgets/settings_display_preferences_section.dart';
import 'widgets/settings_header.dart';
import 'widgets/settings_notifications_section.dart';
import 'widgets/settings_profile_card.dart';

import 'package:electricity_consumption_calculator/core/theme/app_color_palette.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _budgetAlertsEnabled = true;
  bool _readingReminderEnabled = true;
  bool _tariffAlertsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dashboard = ref.watch(settingsDashboardDataProvider);
    final appPreferences = ref.watch(appPreferencesProvider).asData?.value;
    final appearance = switch (appPreferences?.themeMode ?? ThemeMode.light) {
      ThemeMode.light => SettingsAppearanceSelection.light,
      ThemeMode.dark => SettingsAppearanceSelection.dark,
      ThemeMode.system => SettingsAppearanceSelection.system,
    };
    final selectedLocale = appPreferences?.locale ?? Localizations.localeOf(context);

    return Scaffold(
      key: const ValueKey('settings-screen'),
      backgroundColor: AppColorPalette.of(context).background,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final contentWidth = constraints.maxWidth > 480 ? 480.0 : constraints.maxWidth;

            return Center(
              child: SizedBox(
                width: contentWidth,
                child: Column(
                  children: [
                    SettingsHeader(l10n: l10n),
                    Expanded(
                      child: dashboard.when(
                        loading: () => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        error: (error, stackTrace) => Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.large),
                            child: Text(
                              l10n.settingsLoadError,
                              textAlign: TextAlign.center,
                              style: AppTypography.textTheme.bodyMedium?.copyWith(
                                color: AppColorPalette.of(context).onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                        data: (data) => SingleChildScrollView(
                          key: const ValueKey('settings-content-scroll'),
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.gutter,
                            AppSpacing.medium,
                            AppSpacing.gutter,
                            AppSpacing.large,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SettingsProfileCard(l10n: l10n, data: data),
                              const SizedBox(height: AppSpacing.medium),
                              SettingsAccountPreferencesSection(
                                l10n: l10n,
                                data: data,
                                onTariffPressed: () => context.push('/tariff-management'),
                              ),
                              const SizedBox(height: AppSpacing.medium),
                              SettingsDisplayPreferencesSection(
                                l10n: l10n,
                                appearance: appearance,
                                enabled: appPreferences != null,
                                onAppearanceChanged: (value) => unawaited(
                                  ref.read(appPreferencesProvider.notifier).setThemeMode(
                                    switch (value) {
                                      SettingsAppearanceSelection.light => ThemeMode.light,
                                      SettingsAppearanceSelection.dark => ThemeMode.dark,
                                      SettingsAppearanceSelection.system => ThemeMode.system,
                                    },
                                  ),
                                ),
                                locale: selectedLocale,
                                onLocaleChanged: (value) => unawaited(
                                  ref.read(appPreferencesProvider.notifier).setLocale(value),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.medium),
                              SettingsNotificationsSection(
                                l10n: l10n,
                                budgetAlertsEnabled: _budgetAlertsEnabled,
                                readingReminderEnabled: _readingReminderEnabled,
                                tariffAlertsEnabled: _tariffAlertsEnabled,
                                onBudgetAlertsChanged: (value) => setState(
                                  () => _budgetAlertsEnabled = value,
                                ),
                                onReadingReminderChanged: (value) => setState(
                                  () => _readingReminderEnabled = value,
                                ),
                                onTariffAlertsChanged: (value) => setState(
                                  () => _tariffAlertsEnabled = value,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.medium),
                              SettingsAboutSection(l10n: l10n, data: data),
                              SettingsAccountActionsSection(l10n: l10n),
                            ],
                          ),
                        ),
                      ),
                    ),
                    AppBottomNavigationBar(
                      currentIndex: 4,
                      destinations: [
                        NavigationDestination(
                          icon: Icon(Icons.home_outlined),
                          selectedIcon: Icon(Icons.home),
                          label: l10n.homeNavHome,
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.speed),
                          label: l10n.homeNavReadings,
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.analytics_outlined),
                          selectedIcon: Icon(Icons.analytics),
                          label: l10n.homeNavAnalytics,
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.kitchen_outlined),
                          selectedIcon: Icon(Icons.kitchen),
                          label: l10n.homeNavAppliances,
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.settings_outlined),
                          selectedIcon: Icon(Icons.settings),
                          label: l10n.homeNavSettings,
                        ),
                      ],
                      onDestinationSelected: (index) {
                        switch (index) {
                          case 0:
                            context.go('/main-home');
                          case 1:
                            context.go('/reading-history');
                          case 2:
                            context.go('/analytics');
                          case 3:
                            context.go('/appliances');
                          case 4:
                            context.go('/settings');
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
