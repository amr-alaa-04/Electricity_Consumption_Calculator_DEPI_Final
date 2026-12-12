import 'dart:ui';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:workmanager/workmanager.dart';

import '../logging/app_logger.dart';

/// Represents an alert recorded for display in the Home Notification Center.
class NotificationCenterItem {
  const NotificationCenterItem({
    required this.id,
    required this.channelKey,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.route,
  });

  final int id;
  final String channelKey;
  final String title;
  final String body;
  final DateTime timestamp;
  final String route;
}

/// Top-level Workmanager entry point executed in a background isolate.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await NotificationService.initializeChannelsOnly();
      await NotificationService.showDailyReadingReminderNotification();
      return true;
    } catch (error, stackTrace) {
      appLogger.error(
        'Workmanager background notification task failed',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  });
}

/// Manages local notifications (`awesome_notifications`) and daily 8:00 AM
/// background scheduling (`workmanager`) across all app alert channels.
class NotificationService {
  NotificationService._();

  static const String dailyReadingChannelKey = 'daily_reading_channel';
  static const String budgetAlertChannelKey = 'budget_alert_channel';
  static const String tariffAlertChannelKey = 'tariff_alert_channel';

  static const String dailyReadingTaskUniqueName = 'daily_reading_reminder_8am';
  static const String dailyReadingTaskName = 'dailyReadingReminderTask';

  static const int _dailyNotificationId = 8001;
  static const int _testNotificationId = 8002;
  static const int _budget80NotificationId = 8101;
  static const int _budget100NotificationId = 8102;
  static const int _tariffAlertNotificationId = 8201;

  static GoRouter? _router;
  static bool _initialized = false;

  static bool readingReminderActive = true;
  static bool budgetAlertsActive = true;
  static bool tariffAlertsActive = true;

  static final Set<String> _dispatchedBudgetKeys = <String>{};
  static final Set<String> _dispatchedTariffKeys = <String>{};

  static final ValueNotifier<List<NotificationCenterItem>> alertsHistory =
      ValueNotifier<List<NotificationCenterItem>>(const []);

  /// Attaches the root [GoRouter] so tapping a notification can navigate directly.
  static void attachRouter(GoRouter router) {
    _router = router;
  }

  /// Initializes all notification channels (safe to call in background isolates).
  static Future<void> initializeChannelsOnly() async {
    await AwesomeNotifications().initialize(
      null,
      [
        NotificationChannel(
          channelGroupKey: 'reminders_group',
          channelKey: dailyReadingChannelKey,
          channelName: 'Daily Meter Reading Reminders',
          channelDescription:
              'Daily 8:00 AM reminders to log your electricity meter reading.',
          defaultColor: const Color(0xFF0B5D3B),
          ledColor: const Color(0xFF0B5D3B),
          importance: NotificationImportance.High,
          channelShowBadge: true,
          playSound: true,
          enableVibration: true,
        ),
        NotificationChannel(
          channelGroupKey: 'alerts_group',
          channelKey: budgetAlertChannelKey,
          channelName: 'Budget Threshold Alerts',
          channelDescription:
              'Alerts when estimated spending reaches 80% or 100% of your monthly budget.',
          defaultColor: const Color(0xFFD97706),
          ledColor: const Color(0xFFD97706),
          importance: NotificationImportance.High,
          channelShowBadge: true,
          playSound: true,
          enableVibration: true,
        ),
        NotificationChannel(
          channelGroupKey: 'alerts_group',
          channelKey: tariffAlertChannelKey,
          channelName: 'Tariff Tier Alerts',
          channelDescription:
              'Alerts when your consumption enters a higher Egyptian electricity tariff tier.',
          defaultColor: const Color(0xFF0B5D3B),
          ledColor: const Color(0xFF0B5D3B),
          importance: NotificationImportance.High,
          channelShowBadge: true,
          playSound: true,
          enableVibration: true,
        ),
      ],
      channelGroups: [
        NotificationChannelGroup(
          channelGroupKey: 'reminders_group',
          channelGroupName: 'Reminders',
        ),
        NotificationChannelGroup(
          channelGroupKey: 'alerts_group',
          channelGroupName: 'Usage & Budget Alerts',
        ),
      ],
      debug: kDebugMode,
    );
  }

  /// Initializes AwesomeNotifications, tap listeners, and Workmanager.
  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      await initializeChannelsOnly();
      await AwesomeNotifications().setListeners(
        onActionReceivedMethod: onActionReceivedMethod,
      );
      await Workmanager().initialize(
        callbackDispatcher,
        isInDebugMode: kDebugMode,
      );
      _initialized = true;
    } catch (error, stackTrace) {
      appLogger.error(
        'NotificationService initialization failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Handles notification tap actions and navigates to the target screen.
  @pragma('vm:entry-point')
  static Future<void> onActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    final targetRoute =
        receivedAction.payload?['route'] ?? '/readings?method=manual';
    final router = _router;
    if (router != null) {
      router.go(targetRoute);
    }
  }

  /// Requests notification permission if not yet granted.
  static Future<bool> requestPermissionIfNeeded() async {
    try {
      final isAllowed = await AwesomeNotifications().isNotificationAllowed();
      if (isAllowed) return true;
      return await AwesomeNotifications()
          .requestPermissionToSendNotifications();
    } catch (_) {
      return false;
    }
  }

  /// Computes the duration from [now] (or `DateTime.now()`) until the next 8:00 AM.
  static Duration calculateDelayUntilNext8Am([DateTime? now]) {
    final current = now ?? DateTime.now();
    var next8Am = DateTime(current.year, current.month, current.day, 8, 0);
    if (!next8Am.isAfter(current)) {
      next8Am = next8Am.add(const Duration(days: 1));
    }
    return next8Am.difference(current);
  }

  /// Synchronizes the daily 8:00 AM Workmanager reminder with user settings.
  static Future<void> syncReadingReminder({
    required bool enabled,
    bool requestPermissionIfNeeded = false,
  }) async {
    readingReminderActive = enabled;
    if (!enabled) {
      await cancelDailyReminder();
      return;
    }

    if (requestPermissionIfNeeded) {
      final allowed = await NotificationService.requestPermissionIfNeeded();
      if (!allowed) return;
    }

    await scheduleDaily8AmReminder();
  }

  /// Synchronizes Budget threshold alerts with Settings.
  static Future<void> syncBudgetAlerts({
    required bool enabled,
    bool requestPermissionIfNeeded = false,
  }) async {
    budgetAlertsActive = enabled;
    if (!enabled) {
      _dispatchedBudgetKeys.clear();
      try {
        await AwesomeNotifications().cancelNotificationsByChannelKey(
          budgetAlertChannelKey,
        );
      } catch (_) {}
      return;
    }
    if (requestPermissionIfNeeded) {
      await NotificationService.requestPermissionIfNeeded();
    }
  }

  /// Synchronizes Tariff tier alerts with Settings.
  static Future<void> syncTariffAlerts({
    required bool enabled,
    bool requestPermissionIfNeeded = false,
  }) async {
    tariffAlertsActive = enabled;
    if (!enabled) {
      _dispatchedTariffKeys.clear();
      try {
        await AwesomeNotifications().cancelNotificationsByChannelKey(
          tariffAlertChannelKey,
        );
      } catch (_) {}
      return;
    }
    if (requestPermissionIfNeeded) {
      await NotificationService.requestPermissionIfNeeded();
    }
  }

  /// Schedules the 24-hour periodic Workmanager task targeting 8:00 AM local time.
  static Future<void> scheduleDaily8AmReminder() async {
    try {
      final initialDelay = calculateDelayUntilNext8Am();
      await Workmanager().registerPeriodicTask(
        dailyReadingTaskUniqueName,
        dailyReadingTaskName,
        frequency: const Duration(hours: 24),
        initialDelay: initialDelay,
        existingWorkPolicy: ExistingWorkPolicy.update,
      );
    } catch (error, stackTrace) {
      appLogger.error(
        'Failed to schedule daily 8:00 AM reading reminder',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Cancels the scheduled Workmanager task and any active reminder notifications.
  static Future<void> cancelDailyReminder() async {
    try {
      await Workmanager().cancelByUniqueName(dailyReadingTaskUniqueName);
      await AwesomeNotifications().cancelNotificationsByChannelKey(
        dailyReadingChannelKey,
      );
    } catch (error, stackTrace) {
      appLogger.error(
        'Failed to cancel daily reading reminder',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Triggers the daily meter reading reminder notification (used by Workmanager).
  static Future<void> showDailyReadingReminderNotification({
    bool? isArabic,
  }) async {
    final arabic =
        isArabic ?? PlatformDispatcher.instance.locale.languageCode == 'ar';
    final title = arabic
        ? 'تذكير قراءة العداد اليومية ⚡'
        : 'Daily Meter Reading Reminder ⚡';
    final body = arabic
        ? 'صباح الخير! سجّل قراءة عداد الكهرباء اليوم لمتابعة استهلاكك بدقة.'
        : 'Good morning! Log today’s electricity meter reading to keep your tracking accurate.';

    _recordAlert(
      NotificationCenterItem(
        id: _dailyNotificationId,
        channelKey: dailyReadingChannelKey,
        title: title,
        body: body,
        timestamp: DateTime.now(),
        route: '/readings?method=manual',
      ),
    );

    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: _dailyNotificationId,
        channelKey: dailyReadingChannelKey,
        title: title,
        body: body,
        notificationLayout: NotificationLayout.Default,
        category: NotificationCategory.Reminder,
        wakeUpScreen: true,
        payload: const {'route': '/readings?method=manual'},
      ),
    );
  }

  /// Triggers an immediate budget alert when spend reaches 80% or 100% of cap.
  static Future<void> triggerBudgetThresholdAlert({
    required int meterId,
    required int percent,
    required double currentSpendEgp,
    required double capEgp,
    bool? isArabic,
  }) async {
    if (!budgetAlertsActive || capEgp <= 0) return;
    final key = '$meterId-$percent';
    if (_dispatchedBudgetKeys.contains(key)) return;
    _dispatchedBudgetKeys.add(key);

    final arabic =
        isArabic ?? PlatformDispatcher.instance.locale.languageCode == 'ar';
    final isBreach = percent >= 100;
    final title = isBreach
        ? (arabic ? 'تم تجاوز حد الميزانية الشهرية!' : 'Monthly Budget Exceeded!')
        : (arabic
            ? 'تنبيه: وصلت إلى $percent% من ميزانيتك'
            : 'Budget Alert: $percent% Reached');
    final body = arabic
        ? 'الإنفاق الحالي ${currentSpendEgp.toStringAsFixed(0)} ج.م من أصل ${capEgp.toStringAsFixed(0)} ج.م.'
        : 'Current estimated spend is ${currentSpendEgp.toStringAsFixed(0)} EGP of your ${capEgp.toStringAsFixed(0)} EGP cap.';
    final notificationId =
        isBreach ? _budget100NotificationId : _budget80NotificationId;

    _recordAlert(
      NotificationCenterItem(
        id: notificationId,
        channelKey: budgetAlertChannelKey,
        title: title,
        body: body,
        timestamp: DateTime.now(),
        route: '/budget',
      ),
    );

    try {
      final allowed = await AwesomeNotifications().isNotificationAllowed();
      if (!allowed) return;
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: notificationId,
          channelKey: budgetAlertChannelKey,
          title: title,
          body: body,
          notificationLayout: NotificationLayout.Default,
          category: NotificationCategory.Status,
          payload: const {'route': '/budget'},
        ),
      );
    } catch (_) {}
  }

  /// Triggers an alert when consumption enters a higher Egyptian tariff tier.
  static Future<void> triggerTariffTierAlert({
    required int meterId,
    required int tierNumber,
    required double cycleKwh,
    bool? isArabic,
  }) async {
    if (!tariffAlertsActive || tierNumber < 3 || cycleKwh <= 0) return;
    final key = '$meterId-tier-$tierNumber';
    if (_dispatchedTariffKeys.contains(key)) return;
    _dispatchedTariffKeys.add(key);

    final arabic =
        isArabic ?? PlatformDispatcher.instance.locale.languageCode == 'ar';
    final title = arabic
        ? 'تنبيه الشريحة: دخلت الشريحة $tierNumber'
        : 'Tariff Alert: Entered Tier $tierNumber';
    final body = arabic
        ? 'وصل استهلاك الدورة الحالية إلى ${cycleKwh.toStringAsFixed(0)} ك.و.س، مما يرفع سعر الكيلووات.'
        : 'Current cycle usage reached ${cycleKwh.toStringAsFixed(0)} kWh, moving into tariff tier $tierNumber.';

    _recordAlert(
      NotificationCenterItem(
        id: _tariffAlertNotificationId,
        channelKey: tariffAlertChannelKey,
        title: title,
        body: body,
        timestamp: DateTime.now(),
        route: '/tariff-management',
      ),
    );

    try {
      final allowed = await AwesomeNotifications().isNotificationAllowed();
      if (!allowed) return;
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _tariffAlertNotificationId,
          channelKey: tariffAlertChannelKey,
          title: title,
          body: body,
          notificationLayout: NotificationLayout.Default,
          category: NotificationCategory.Status,
          payload: const {'route': '/tariff-management'},
        ),
      );
    } catch (_) {}
  }

  /// Immediately triggers a test notification so the user can verify delivery.
  static Future<bool> showTestNotification({bool? isArabic}) async {
    final allowed = await requestPermissionIfNeeded();
    if (!allowed) return false;

    final arabic =
        isArabic ?? PlatformDispatcher.instance.locale.languageCode == 'ar';
    final title = arabic
        ? 'اختبار إشعار قراءة العداد ⚡'
        : 'Test Meter Reading Reminder ⚡';
    final body = arabic
        ? 'الإشعارات تعمل بنجاح! سيتم تذكيرك يومياً الساعة 8:00 صباحاً.'
        : 'Notifications are working! You will be reminded daily at 8:00 AM.';

    _recordAlert(
      NotificationCenterItem(
        id: _testNotificationId,
        channelKey: dailyReadingChannelKey,
        title: title,
        body: body,
        timestamp: DateTime.now(),
        route: '/readings?method=manual',
      ),
    );

    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: _testNotificationId,
        channelKey: dailyReadingChannelKey,
        title: title,
        body: body,
        notificationLayout: NotificationLayout.Default,
        category: NotificationCategory.Reminder,
        payload: const {'route': '/readings?method=manual'},
      ),
    );
    return true;
  }

  static void clearHistory() {
    alertsHistory.value = const [];
  }

  static void _recordAlert(NotificationCenterItem item) {
    final next = [item, ...alertsHistory.value];
    if (next.length > 20) {
      next.removeRange(20, next.length);
    }
    alertsHistory.value = List<NotificationCenterItem>.unmodifiable(next);
  }
}
