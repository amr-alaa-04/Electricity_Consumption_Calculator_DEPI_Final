import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/logging/app_logger.dart';

export 'app/app.dart' show MyApp;

const _supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://jeytdlwpwwtduezxoutj.supabase.co',
);
const _supabaseAnonKey = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue: 'sb_publishable_k7JQbk7JHKCsvKeULK69Vg_pit2pVQk',
);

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
    appLogger.error(
      'Uncaught platform error',
      error: error,
      stackTrace: stackTrace,
    );
    return true;
  };

  runZonedGuarded(
        () async {
      WidgetsFlutterBinding.ensureInitialized();

      await Supabase.initialize(
        url: _supabaseUrl,
        anonKey: _supabaseAnonKey,
      );

      runApp(const ProviderScope(child: MyApp()));
    },
        (error, stackTrace) {
      appLogger.error(
        'Uncaught asynchronous error',
        error: error,
        stackTrace: stackTrace,
      );
    },
  );
}