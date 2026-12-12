import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/database/active_meter_controller.dart';
import 'core/database/app_database.dart';
import 'core/database/app_database_scope.dart';
import 'core/logging/app_logger.dart';
import 'core/notifications/notification_service.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
export 'app/app.dart' show MyApp;

void main() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    appLogger.error(
      'Flutter framework error',
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    appLogger.error('Uncaught platform error', error: error, stackTrace: stackTrace);
    return true;
  };

  runZonedGuarded(    
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      const supabaseUrl = String.fromEnvironment(
        'SUPABASE_URL',
        defaultValue: 'https://jeytdlwpwwtduezxoutj.supabase.co',
      );
      const supabaseAnonKey = String.fromEnvironment(
        'SUPABASE_ANON_KEY',
        defaultValue: 'sb_publishable_k7JQbk7JHKCsvKeULK69Vg_pit2pVQk',
      );
      if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
        try {
          await Supabase.initialize(
            url: supabaseUrl,
            anonKey: supabaseAnonKey,
          );
        } catch (error, stackTrace) {
          appLogger.error(
            'Supabase initialization failed; falling back to local auth',
            error: error,
            stackTrace: stackTrace,
          );
        }
      }

      try {
        await NotificationService.initialize();

        final authController = Get.put<AuthController>(
          AuthController(),
          permanent: true,
        );
        await authController.restoreSession();

        final initialScope = authController.currentScopeId;
        AppDatabaseScope.setInitialScope(initialScope);
        final db = await AppDatabase.openAndInitialize(
          databaseName: AppDatabaseScope.databaseNameForScope(initialScope),
        );
        Get.put<AppDatabase>(db, permanent: true);
        final activeMeterController = Get.put<ActiveMeterController>(
          ActiveMeterController(),
          permanent: true,
        );
        await activeMeterController.refreshMeter();

        final settings = await db.settingsDao.getSettings();
        final reminderEnabled = settings?.readingReminderEnabled ?? true;
        final tariffAlertsEnabled = settings?.tariffAlertsEnabled ?? true;
        final activeMeterId = activeMeterController.activeMeter.value?.id;
        final budgetConfig = activeMeterId != null
            ? await db.budgetDao.getBudgetForMeter(activeMeterId)
            : null;
        final budgetAlertsEnabled = budgetConfig == null
            ? true
            : (budgetConfig.preventiveAlert80 || budgetConfig.breachAlert100);

        await NotificationService.syncBudgetAlerts(
          enabled: budgetAlertsEnabled,
        );
        await NotificationService.syncTariffAlerts(
          enabled: tariffAlertsEnabled,
        );
        if (reminderEnabled) {
          await NotificationService.syncReadingReminder(
            enabled: true,
            requestPermissionIfNeeded: true,
          );
        }

        runApp(const ProviderScope(child: MyApp()));
      } catch (error, stackTrace) {
        appLogger.error(
          'Database initialization failed',
          error: error,
          stackTrace: stackTrace,
        );
        runApp(_DatabaseRecoveryApp(errorMessage: error.toString()));
      }
    },
    (error, stackTrace) {
      appLogger.error('Uncaught asynchronous error', error: error, stackTrace: stackTrace);
    },
  );
}

class _DatabaseRecoveryApp extends StatelessWidget {
  const _DatabaseRecoveryApp({required this.errorMessage});

  final String errorMessage;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Unable to initialize local storage.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  errorMessage,
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: main,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
