import 'dart:async';

import 'package:get/get.dart';

import '../../features/analytics/presentation/controllers/analytics_controller.dart';
import '../../features/appliances/presentation/controllers/appliances_controller.dart';
import '../../features/bill_breakdown/presentation/controllers/bill_breakdown_controller.dart';
import '../../features/budget/presentation/controllers/budget_management_controller.dart';
import '../../features/readings/presentation/controllers/reading_history_controller.dart';
import '../../features/readings/presentation/controllers/readings_controller.dart';
import '../../features/tariff_management/presentation/controllers/tariff_management_controller.dart';
import 'active_meter_controller.dart';
import 'app_database.dart';

/// Manages per-user and Guest SQLite database isolation by switching the
/// active [AppDatabase] instance registered in GetX.
class AppDatabaseScope {
  AppDatabaseScope._();

  static String _currentScope = 'guest';

  static String get currentScope => _currentScope;

  static void setInitialScope(String scope) {
    _currentScope = _normalize(scope);
  }

  static String databaseNameForScope(String scope) {
    final normalized = _normalize(scope);
    return 'electricity_calculator_$normalized.db';
  }

  static String _normalize(String scope) {
    final sanitized = scope.trim().replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return sanitized.isEmpty ? 'guest' : sanitized;
  }

  /// Switches the active [AppDatabase] to [scope] (e.g., Supabase user ID or `'guest'`),
  /// closing the previous database and refreshing dependent GetX controllers.
  static Future<void> switchScope(String scope) async {
    final normalized = _normalize(scope);
    if (_currentScope == normalized && Get.isRegistered<AppDatabase>()) {
      return;
    }
    _currentScope = normalized;

    if (!Get.isRegistered<AppDatabase>()) {
      return;
    }

    final previousDb = Get.find<AppDatabase>();
    final newDb = await AppDatabase.openAndInitialize(
      databaseName: databaseNameForScope(normalized),
    );
    await Get.delete<AppDatabase>(force: true);
    Get.put<AppDatabase>(newDb, permanent: true);
    await previousDb.close();

    if (Get.isRegistered<ActiveMeterController>()) {
      await Get.find<ActiveMeterController>().rebindDatabase();
    }
    if (Get.isRegistered<ReadingsController>()) {
      unawaited(Get.find<ReadingsController>().refreshActiveMeter());
    }
    if (Get.isRegistered<ReadingHistoryController>()) {
      unawaited(Get.find<ReadingHistoryController>().refreshForActiveMeter());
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
  }
}
