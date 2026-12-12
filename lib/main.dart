import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

import 'app/app.dart';
import 'core/database/active_meter_controller.dart';
import 'core/database/app_database.dart';
import 'core/logging/app_logger.dart';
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
      try {
        final db = await AppDatabase.openAndInitialize();
        Get.put<AppDatabase>(db, permanent: true);
        final activeMeterController = Get.put<ActiveMeterController>(
          ActiveMeterController(),
          permanent: true,
        );
        await activeMeterController.refreshMeter();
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
