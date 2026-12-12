import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';

import '../../../core/database/active_meter_controller.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/entities/app_settings_entity.dart';
import '../../../core/database/entities/budget_config_entity.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/theme/app_shape_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/navigation/app_bottom_navigation_bar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../analytics/presentation/controllers/analytics_controller.dart';
import '../../appliances/presentation/controllers/appliances_controller.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../../bill_breakdown/presentation/controllers/bill_breakdown_controller.dart';
import '../../budget/presentation/controllers/budget_management_controller.dart';
import '../../readings/presentation/controllers/readings_controller.dart';
import '../../tariff_management/presentation/controllers/tariff_management_controller.dart';
import '../domain/entities/settings_dashboard_data.dart';
import '../settings_providers.dart';
import '../../../app/app_preferences_controller.dart';
import 'settings_control_selection.dart';
import 'widgets/settings_about_section.dart';
import 'widgets/settings_account_actions_section.dart';
import 'widgets/settings_account_preferences_section.dart';
import 'widgets/settings_display_preferences_section.dart';
import 'widgets/settings_header.dart';
import 'widgets/settings_meters_section.dart';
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
  bool _keepLast6MonthsOnly = true;
  int _billingCycleStartDay = 1;
  bool _isLoadingSettings = true;
  AppSettingsEntity? _persistedSettings;
  Worker? _activeMeterWorker;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<ActiveMeterController>()) {
      Get.put<ActiveMeterController>(ActiveMeterController(), permanent: true);
    }
    _activeMeterWorker = ever(
      Get.find<ActiveMeterController>().activeMeter,
      (_) => unawaited(_loadActiveMeterBudgetSettings()),
    );
    unawaited(_loadPersistedSettings());
    unawaited(_loadActiveMeterBudgetSettings());
  }

  @override
  void dispose() {
    _activeMeterWorker?.dispose();
    super.dispose();
  }

  Future<void> _loadPersistedSettings() async {
    if (!Get.isRegistered<AppDatabase>()) {
      _isLoadingSettings = false;
      return;
    }
    try {
      final settings = await Get.find<AppDatabase>().settingsDao.getSettings();
      if (!mounted) return;
      if (settings != null) {
        setState(() {
          _persistedSettings = settings;
          _readingReminderEnabled = settings.readingReminderEnabled;
          _tariffAlertsEnabled = settings.tariffAlertsEnabled;
          _keepLast6MonthsOnly = settings.keepLast6MonthsOnly;
        });
      }
    } finally {
      _isLoadingSettings = false;
    }
  }

  Future<void> _loadActiveMeterBudgetSettings() async {
    if (!Get.isRegistered<AppDatabase>()) return;
    final db = Get.find<AppDatabase>();
    final meter = Get.find<ActiveMeterController>().activeMeter.value ??
        await db.meterDao.getActiveMeter();
    if (meter?.id == null) {
      if (!mounted) return;
      setState(() {
        _billingCycleStartDay = 1;
        _budgetAlertsEnabled = true;
      });
      return;
    }
    final config = await db.budgetDao.getBudgetForMeter(meter!.id!);
    if (!mounted) return;
    setState(() {
      _billingCycleStartDay = (config?.billingCycleStartDay ?? 1).clamp(1, 28);
      _budgetAlertsEnabled =
          (config?.preventiveAlert80 ?? true) || (config?.breachAlert100 ?? true);
    });
  }

  Future<void> _persistActiveMeterBudgetSettings({
    int? billingCycleStartDay,
    bool? budgetAlertsEnabled,
  }) async {
    if (!Get.isRegistered<AppDatabase>()) return;
    final db = Get.find<AppDatabase>();
    final meter = Get.find<ActiveMeterController>().activeMeter.value ??
        await db.meterDao.getActiveMeter();
    if (meter?.id == null) return;
    final meterId = meter!.id!;
    final existing = await db.budgetDao.getBudgetForMeter(meterId);
    final cycleDay = (billingCycleStartDay ?? _billingCycleStartDay).clamp(1, 28);
    // Preserve granular 80%/100% alert preferences when only cycle day changes.
    final preventive80 = budgetAlertsEnabled ?? (existing?.preventiveAlert80 ?? true);
    final breach100 = budgetAlertsEnabled ?? (existing?.breachAlert100 ?? true);

    await db.safeSaveBudgetConfig(
      BudgetConfigEntity(
        id: existing?.id,
        meterId: meterId,
        monthlyCapEgp: existing?.monthlyCapEgp ?? 0.0,
        billingCycleStartDay: cycleDay,
        optimizationMode: existing?.optimizationMode ?? 'balanced',
        isAutoSmartMode: existing?.isAutoSmartMode ?? true,
        preventiveAlert80: preventive80,
        breachAlert100: breach100,
      ),
    );

    if (Get.isRegistered<ReadingsController>()) {
      unawaited(Get.find<ReadingsController>().refreshActiveMeter());
    }
    if (Get.isRegistered<AnalyticsController>()) {
      unawaited(Get.find<AnalyticsController>().loadDashboardData());
    }
    if (Get.isRegistered<BudgetManagementController>()) {
      unawaited(Get.find<BudgetManagementController>().loadBudget());
    }
    if (Get.isRegistered<BillBreakdownController>()) {
      unawaited(Get.find<BillBreakdownController>().loadLiveBill());
    }
    if (Get.isRegistered<TariffManagementController>()) {
      unawaited(Get.find<TariffManagementController>().loadTariffData());
    }
  }

  Future<void> _pickBillingCycleStartDay() async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    var tempDay = _billingCycleStartDay;
    final selected = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            isArabic ? 'يوم بداية دورة الفاتورة' : 'Billing Cycle Start Day',
          ),
          content: SizedBox(
            width: 300,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var day = 1; day <= 28; day++)
                  ChoiceChip(
                    label: Text('$day'),
                    selected: tempDay == day,
                    onSelected: (_) => setDialogState(() => tempDay = day),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(isArabic ? 'إلغاء' : 'Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(tempDay),
              child: Text(isArabic ? 'حفظ' : 'Save'),
            ),
          ],
        ),
      ),
    );
    if (selected == null || selected == _billingCycleStartDay) return;
    setState(() => _billingCycleStartDay = selected);
    await _persistActiveMeterBudgetSettings(billingCycleStartDay: selected);
  }

  Future<void> _persistNotificationSettings() async {
    if (!Get.isRegistered<AppDatabase>()) return;
    final db = Get.find<AppDatabase>();
    // Always merge with the latest persisted row so we never clobber
    // themeMode, localeCode, or activeMeterId if toggled before init finishes.
    final latestDbSettings =
        _isLoadingSettings ? await db.settingsDao.getSettings() : null;
    final base =
        latestDbSettings ??
        _persistedSettings ??
        await db.settingsDao.getSettings() ??
        const AppSettingsEntity(
          id: 1,
          themeMode: 'light',
          localeCode: 'en',
          keepLast6MonthsOnly: true,
          readingReminderEnabled: true,
          tariffAlertsEnabled: true,
        );
    final updated = AppSettingsEntity(
      id: 1,
      activeMeterId: base.activeMeterId,
      themeMode: base.themeMode,
      localeCode: base.localeCode,
      keepLast6MonthsOnly: _keepLast6MonthsOnly,
      readingReminderEnabled: _readingReminderEnabled,
      tariffAlertsEnabled: _tariffAlertsEnabled,
    );
    _persistedSettings = updated;
    await db.settingsDao.upsertSettings(updated);
    if (_keepLast6MonthsOnly) {
      await db.enforceSixMonthRetention();
    }
  }

  Future<void> _handleKeepLast6MonthsChanged(bool value) async {
    if (value) {
      final isArabic = Localizations.localeOf(context).languageCode == 'ar';
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            isArabic
                ? 'تفعيل الحذف التلقائي؟'
                : 'Enable 6-Month Retention?',
          ),
          content: Text(
            isArabic
                ? 'سيؤدي تفعيل هذا الخيار إلى حذف جميع القراءات الأقدم من 6 أشهر عبر كل العدادات فوراً.'
                : 'Enabling this will immediately delete all readings older than 6 months across all meters.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(isArabic ? 'إلغاء' : 'Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(isArabic ? 'تفعيل' : 'Enable'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() => _keepLast6MonthsOnly = value);
    await _persistNotificationSettings();
  }

  Future<void> _confirmAndResetActiveMeterData() async {
    if (!Get.isRegistered<AppDatabase>()) return;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final db = Get.find<AppDatabase>();
    final activeMeter = Get.find<ActiveMeterController>().activeMeter.value ??
        await db.meterDao.getActiveMeter();
    if (activeMeter?.id == null || !mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isArabic ? 'إعادة تعيين بيانات العداد؟' : 'Reset Active Meter Data?',
        ),
        content: Text(
          isArabic
              ? 'سيتم مسح قراءات وأجهزة وميزانية "${activeMeter!.label}" فقط، ولن تتأثر العدادات الأخرى.'
              : 'This will clear readings, appliances, and budget data for "${activeMeter!.label}" only. Other meters will remain untouched.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColorPalette.of(ctx).error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(isArabic ? 'مسح البيانات' : 'Reset Data'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await db.clearMeterData(activeMeter!.id!);
    if (Get.isRegistered<ActiveMeterController>()) {
      await Get.find<ActiveMeterController>().refreshMeter();
    }
    if (Get.isRegistered<ReadingsController>()) {
      unawaited(Get.find<ReadingsController>().refreshActiveMeter());
    }
    if (Get.isRegistered<AppliancesController>()) {
      unawaited(Get.find<AppliancesController>().refreshForActiveMeter());
    }
    if (Get.isRegistered<BudgetManagementController>()) {
      unawaited(Get.find<BudgetManagementController>().loadBudget());
    }
    if (Get.isRegistered<AnalyticsController>()) {
      unawaited(Get.find<AnalyticsController>().loadDashboardData());
    }
    if (Get.isRegistered<BillBreakdownController>()) {
      unawaited(Get.find<BillBreakdownController>().loadLiveBill());
    }
    if (Get.isRegistered<TariffManagementController>()) {
      unawaited(Get.find<TariffManagementController>().loadTariffData());
    }
    await _loadActiveMeterBudgetSettings();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تمت إعادة تعيين بيانات ${activeMeter.label}'
                : 'Reset data for ${activeMeter.label}',
          ),
        ),
      );
  }

  Future<void> _confirmAndLogout() async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isArabic ? 'تسجيل الخروج' : 'Log Out'),
        content: Text(
          isArabic
              ? 'هل تريد العودة إلى شاشة تسجيل الدخول؟ ستظل عداداتك وبياناتك محفوظة محلياً.'
              : 'Return to the login screen? Your saved meters and data will remain stored locally.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(isArabic ? 'تسجيل الخروج' : 'Log Out'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      if (Get.isRegistered<AuthController>()) {
        await Get.find<AuthController>().logout();
      }
      if (!mounted) return;
      context.go('/welcome-login');
    }
  }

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
                          child: Obx(() {
                            final meterCtrl = Get.find<ActiveMeterController>();
                            final activeMeter = meterCtrl.activeMeter.value;
                            final isDigital = meterCtrl.isDigitalPrepaid;
                            final isArabic =
                                Localizations.localeOf(context).languageCode ==
                                'ar';
                            var profileData = data;
                            if (Get.isRegistered<AuthController>()) {
                              final auth = Get.find<AuthController>();
                              final user = auth.currentUser.value;
                              if (auth.isAuthenticated.value && user != null) {
                                profileData = SettingsDashboardData(
                                  profileInitials: user.initials,
                                  profileName: user.fullName.isNotEmpty
                                      ? user.fullName
                                      : data.profileName,
                                  profileEmail: user.email.isNotEmpty
                                      ? user.email
                                      : (user.phone.isNotEmpty
                                            ? user.phone
                                            : data.profileEmail),
                                  isProfileVerified: true,
                                  defaultMeterNumber: data.defaultMeterNumber,
                                  isDefaultMeterActive:
                                      data.isDefaultMeterActive,
                                  tariffEffectivePeriod:
                                      data.tariffEffectivePeriod,
                                  activeTariffTier: data.activeTariffTier,
                                  appVersion: data.appVersion,
                                );
                              } else if (auth.isGuest.value) {
                                profileData = SettingsDashboardData(
                                  profileInitials: 'GU',
                                  profileName:
                                      isArabic ? 'حساب ضيف' : 'Guest User',
                                  profileEmail: isArabic
                                      ? 'سجّل الدخول لفتح ميزة الميزانية'
                                      : 'Sign in to unlock Budget',
                                  isProfileVerified: false,
                                  defaultMeterNumber: data.defaultMeterNumber,
                                  isDefaultMeterActive:
                                      data.isDefaultMeterActive,
                                  tariffEffectivePeriod:
                                      data.tariffEffectivePeriod,
                                  activeTariffTier: data.activeTariffTier,
                                  appVersion: data.appVersion,
                                );
                              }
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SettingsProfileCard(
                                  l10n: l10n,
                                  data: profileData,
                                ),
                                const SizedBox(height: AppSpacing.medium),
                                const SettingsMetersSection(),
                                const SizedBox(height: AppSpacing.medium),
                                SettingsAccountPreferencesSection(
                                  l10n: l10n,
                                  data: data,
                                  showBillingCycleStartDay:
                                      !isDigital && activeMeter != null,
                                  billingCycleStartDay: _billingCycleStartDay,
                                  onBillingCycleStartDayPressed:
                                      _pickBillingCycleStartDay,
                                  onTariffPressed: () =>
                                      context.push('/tariff-management'),
                                  onBillBreakdownPressed: () =>
                                      context.push('/bill-breakdown'),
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
                                  isDigitalPrepaid: isDigital,
                                  budgetAlertsEnabled: _budgetAlertsEnabled,
                                  readingReminderEnabled: _readingReminderEnabled,
                                  tariffAlertsEnabled: _tariffAlertsEnabled,
                                  keepLast6MonthsOnly: _keepLast6MonthsOnly,
                                  onBudgetAlertsChanged: (value) {
                                    setState(
                                      () => _budgetAlertsEnabled = value,
                                    );
                                    unawaited(
                                      _persistActiveMeterBudgetSettings(
                                        budgetAlertsEnabled: value,
                                      ),
                                    );
                                    unawaited(
                                      NotificationService.syncBudgetAlerts(
                                        enabled: value,
                                        requestPermissionIfNeeded: true,
                                      ),
                                    );
                                  },
                                  onReadingReminderChanged: (value) {
                                    setState(
                                      () => _readingReminderEnabled = value,
                                    );
                                    unawaited(_persistNotificationSettings());
                                    unawaited(
                                      NotificationService.syncReadingReminder(
                                        enabled: value,
                                        requestPermissionIfNeeded: true,
                                      ),
                                    );
                                  },
                                  onTestNotificationPressed: () async {
                                    final sent = await NotificationService
                                        .showTestNotification(
                                      isArabic: Localizations.localeOf(context)
                                              .languageCode ==
                                          'ar',
                                    );
                                    if (!context.mounted) return;
                                    final ar = Localizations.localeOf(context)
                                            .languageCode ==
                                        'ar';
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            sent
                                                ? (ar
                                                    ? 'تم إرسال الإشعار التجريبي'
                                                    : 'Test notification sent')
                                                : (ar
                                                    ? 'يرجى السماح بالإشعارات من إعدادات الجهاز'
                                                    : 'Please allow notification permissions in device settings'),
                                          ),
                                        ),
                                      );
                                  },
                                  onTariffAlertsChanged: (value) {
                                    setState(
                                      () => _tariffAlertsEnabled = value,
                                    );
                                    unawaited(_persistNotificationSettings());
                                    unawaited(
                                      NotificationService.syncTariffAlerts(
                                        enabled: value,
                                        requestPermissionIfNeeded: true,
                                      ),
                                    );
                                  },
                                  onKeepLast6MonthsChanged: (value) =>
                                      unawaited(_handleKeepLast6MonthsChanged(value)),
                                ),
                                const SizedBox(height: AppSpacing.medium),
                                SettingsAboutSection(l10n: l10n, data: data),
                                SettingsAccountActionsSection(
                                  l10n: l10n,
                                  onClearActiveMeterDataPressed:
                                      activeMeter != null
                                          ? _confirmAndResetActiveMeterData
                                          : null,
                                  onLogoutPressed: _confirmAndLogout,
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                    AppBottomNavigationBar.primary(context, currentIndex: 4),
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
