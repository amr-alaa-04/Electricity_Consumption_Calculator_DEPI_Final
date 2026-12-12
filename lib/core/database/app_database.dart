import 'dart:async';

import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

import 'converters/date_time_converter.dart';
import 'daos/appliance_dao.dart';
import 'daos/budget_dao.dart';
import 'daos/meter_dao.dart';
import 'daos/reading_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/tariff_dao.dart';
import 'entities/app_settings_entity.dart';
import 'entities/appliance_entity.dart';
import 'entities/budget_config_entity.dart';
import 'entities/meter_entity.dart';
import 'entities/or_allocation_entity.dart';
import 'entities/reading_record_entity.dart';
import 'entities/tariff_tier_entity.dart';
import 'entities/tariff_version_entity.dart';

part 'app_database.g.dart';

@TypeConverters([DateTimeConverter])
@Database(
  version: 6,
  entities: [
    MeterEntity,
    TariffVersionEntity,
    TariffTierEntity,
    ReadingRecordEntity,
    ApplianceEntity,
    BudgetConfigEntity,
    OrAllocationEntity,
    AppSettingsEntity,
  ],
)
abstract class AppDatabase extends FloorDatabase {
  MeterDao get meterDao;
  ReadingDao get readingDao;
  ApplianceDao get applianceDao;
  TariffDao get tariffDao;
  BudgetDao get budgetDao;
  SettingsDao get settingsDao;

  /// Opens the local SQLite database, seeds initial Egyptian tariff, default meter,
  /// and settings on first launch, and enforces the 6-month retention policy.
  static Future<AppDatabase> openAndInitialize({
    String databaseName = 'electricity_calculator.db',
  }) async {
    final db = await $FloorAppDatabase
        .databaseBuilder(databaseName)
        .addMigrations([
          Migration(1, 2, (database) async {
            await database.execute(
              'ALTER TABLE appliances ADD COLUMN voltage REAL NOT NULL DEFAULT 220.0',
            );
          }),
          Migration(2, 3, (database) async {
            await database.execute(
              'ALTER TABLE reading_records ADD COLUMN daysElapsed INTEGER NOT NULL DEFAULT 0',
            );
            await database.execute(
              'ALTER TABLE reading_records ADD COLUMN isBaseline INTEGER NOT NULL DEFAULT 0',
            );
          }),
          Migration(3, 4, (database) async {
            await database.execute(
              'ALTER TABLE appliances ADD COLUMN isLed INTEGER NOT NULL DEFAULT 1',
            );
          }),
          Migration(4, 5, (database) async {
            await database.execute(
              "ALTER TABLE meters ADD COLUMN meterType TEXT NOT NULL DEFAULT 'Digital'",
            );
            await database.execute(
              'ALTER TABLE meters ADD COLUMN createdAt INTEGER NOT NULL DEFAULT 0',
            );
          }),
          Migration(5, 6, (database) async {
            await database.execute(
              'ALTER TABLE appliances ADD COLUMN meterId INTEGER NOT NULL DEFAULT 1',
            );
            await database.execute(
              'ALTER TABLE or_appliance_allocations ADD COLUMN meterId INTEGER NOT NULL DEFAULT 1',
            );
            await database.execute(
              'UPDATE appliances SET meterId = COALESCE((SELECT id FROM meters WHERE isActive = 1 LIMIT 1), (SELECT id FROM meters LIMIT 1), 1)',
            );
            await database.execute(
              'UPDATE or_appliance_allocations SET meterId = COALESCE((SELECT meterId FROM budget_configs WHERE budget_configs.id = or_appliance_allocations.budgetConfigId LIMIT 1), (SELECT id FROM meters WHERE isActive = 1 LIMIT 1), (SELECT id FROM meters LIMIT 1), 1)',
            );
            await database.execute(
              'CREATE INDEX IF NOT EXISTS index_appliances_meterId ON appliances (meterId)',
            );
            await database.execute(
              'CREATE INDEX IF NOT EXISTS index_or_appliance_allocations_meterId ON or_appliance_allocations (meterId)',
            );
          }),
        ])
        .addCallback(
          Callback(
            onCreate: (database, version) async {
              final versionId = await database.insert('tariff_versions', {
                'code': 'egypt-2024-01',
                'name': 'Egyptian Residential Tariff 2024/2025',
                'kind': 'reference',
                'isActive': 1,
                'effectiveFrom': DateTime(2024, 1, 1).millisecondsSinceEpoch,
              });

              const defaultTiers = [
                (1, 0.0, 50.0, 0.68, 1.0),
                (2, 50.0, 100.0, 0.78, 2.0),
                (3, 100.0, 200.0, 0.95, 6.0),
                (4, 200.0, 350.0, 1.55, 11.0),
                (5, 350.0, 650.0, 1.95, 15.0),
                (6, 650.0, 1000.0, 2.10, 25.0),
                (7, 1000.0, null, 2.23, 40.0),
              ];
              for (final (num, start, end, rate, fee) in defaultTiers) {
                await database.insert('tariff_tiers', {
                  'tariffVersionId': versionId,
                  'tierNumber': num,
                  'rangeStartKwh': start,
                  'rangeEndKwh': end,
                  'rateEgpPerKwh': rate,
                  'customerServiceCharge': fee,
                });
              }

              await database.insert('app_settings', {
                'id': 1,
                'activeMeterId': null,
                'themeMode': 'light',
                'localeCode': null,
                'readingReminderEnabled': 1,
                'tariffAlertsEnabled': 1,
                'keepLast6MonthsOnly': 1,
              });
            },
          ),
        )
        .build();

    await db.enforceSixMonthRetention();
    return db;
  }

  Future<T> _inTransaction<T>(
    Future<T> Function(sqflite.DatabaseExecutor txn) action,
  ) {
    final db = database;
    if (db is sqflite.Database) {
      return db.transaction(action);
    }
    return action(db);
  }

  void _notifyTables(Iterable<String> tables) {
    if (changeListener.isClosed) return;
    for (final table in tables) {
      changeListener.add(table);
    }
  }

  /// Safely inserts or updates a [BudgetConfigEntity] without triggering
  /// `INSERT OR REPLACE` cascade deletions on `or_appliance_allocations`.
  Future<int> safeSaveBudgetConfig(BudgetConfigEntity config) async {
    final savedId = await _inTransaction<int>((txn) async {
      final existing = await txn.query(
        'budget_configs',
        columns: ['id'],
        where: 'meterId = ?',
        whereArgs: [config.meterId],
        limit: 1,
      );
      final values = <String, Object?>{
        'meterId': config.meterId,
        'monthlyCapEgp': config.monthlyCapEgp,
        'billingCycleStartDay': config.billingCycleStartDay.clamp(1, 28),
        'optimizationMode': config.optimizationMode,
        'isAutoSmartMode': config.isAutoSmartMode ? 1 : 0,
        'preventiveAlert80': config.preventiveAlert80 ? 1 : 0,
        'breachAlert100': config.breachAlert100 ? 1 : 0,
      };
      if (existing.isNotEmpty) {
        final existingId = existing.first['id'] as int;
        await txn.update(
          'budget_configs',
          values,
          where: 'id = ?',
          whereArgs: [existingId],
        );
        return existingId;
      }
      return txn.insert('budget_configs', values);
    });
    _notifyTables(const ['budget_configs']);
    return savedId;
  }

  /// Safely inserts or updates an [ApplianceEntity] without triggering
  /// `INSERT OR REPLACE` cascade deletions on `or_appliance_allocations`.
  Future<int> safeSaveAppliance(ApplianceEntity appliance) async {
    final savedId = await _inTransaction<int>((txn) async {
      final values = <String, Object?>{
        'meterId': appliance.meterId,
        'name': appliance.name,
        'category': appliance.category,
        'ratedPowerWatts': appliance.ratedPowerWatts,
        'voltage': appliance.voltage,
        'quantity': appliance.quantity,
        'isLed': appliance.isLed ? 1 : 0,
        'operatingHoursPerDay': appliance.operatingHoursPerDay,
        'operatingDaysPerMonth': appliance.operatingDaysPerMonth,
        'standbyPowerWatts': appliance.standbyPowerWatts,
        'userRank': appliance.userRank,
        'notes': appliance.notes,
      };
      if (appliance.id != null) {
        final updated = await txn.update(
          'appliances',
          values,
          where: 'id = ?',
          whereArgs: [appliance.id],
        );
        if (updated > 0) return appliance.id!;
      }
      return txn.insert('appliances', values);
    });
    _notifyTables(const ['appliances']);
    return savedId;
  }

  /// Atomically switches the active meter in a single transaction and notifies watchers.
  Future<void> activateMeterAtomically(int meterId) async {
    await _inTransaction<void>((txn) async {
      await txn.update('meters', {'isActive': 0});
      await txn.update(
        'meters',
        {'isActive': 1},
        where: 'id = ?',
        whereArgs: [meterId],
      );
      await txn.update(
        'app_settings',
        {'activeMeterId': meterId},
        where: 'id = 1',
      );
    });
    _notifyTables(const ['meters', 'app_settings']);
  }

  /// Atomically creates a new meter, marks it active, and seeds its default budget.
  Future<int> createMeterAndActivateAtomically({
    required String meterNumber,
    required String label,
    required String meterType,
    required int createdAt,
  }) async {
    final meterId = await _inTransaction<int>((txn) async {
      await txn.update('meters', {'isActive': 0});
      final insertedId = await txn.insert('meters', {
        'meterNumber': meterNumber,
        'label': label,
        'isActive': 1,
        'meterType': meterType,
        'createdAt': createdAt,
      });
      await txn.insert('budget_configs', {
        'meterId': insertedId,
        'monthlyCapEgp': 0.0,
        'billingCycleStartDay': 1,
        'optimizationMode': 'balanced',
        'isAutoSmartMode': 1,
        'preventiveAlert80': 1,
        'breachAlert100': 1,
      });
      await txn.update(
        'app_settings',
        {'activeMeterId': insertedId},
        where: 'id = 1',
      );
      return insertedId;
    });
    _notifyTables(const ['meters', 'budget_configs', 'app_settings']);
    return meterId;
  }

  /// Atomically replaces OR allocations for [meterId] / [configId].
  Future<void> replaceAllocationsAtomically({
    required int meterId,
    required int configId,
    required List<OrAllocationEntity> rows,
  }) async {
    await _inTransaction<void>((txn) async {
      await txn.delete(
        'or_appliance_allocations',
        where: 'meterId = ? OR budgetConfigId = ?',
        whereArgs: [meterId, configId],
      );
      for (final row in rows) {
        await txn.insert('or_appliance_allocations', {
          'meterId': row.meterId,
          'budgetConfigId': row.budgetConfigId,
          'applianceId': row.applianceId,
          'allocatedUnits': row.allocatedUnits,
          'allocatedKwh': row.allocatedKwh,
          'estimatedCostEgp': row.estimatedCostEgp,
          'computedAt': row.computedAt,
        });
      }
    });
    _notifyTables(const ['or_appliance_allocations']);
  }

  /// Clears all user-entered readings, appliances, and OR allocations while
  /// preserving reference Egyptian tariff tiers and app settings.
  Future<void> clearAllUserData() async {
    await _inTransaction<void>((txn) async {
      await txn.delete('or_appliance_allocations');
      await txn.delete('reading_records');
      await txn.delete('appliances');
      await txn.update('budget_configs', {
        'monthlyCapEgp': 0.0,
        'billingCycleStartDay': 1,
        'optimizationMode': 'balanced',
        'isAutoSmartMode': 1,
        'preventiveAlert80': 1,
        'breachAlert100': 1,
      });
    });
    _notifyTables(const [
      'or_appliance_allocations',
      'reading_records',
      'appliances',
      'budget_configs',
    ]);
  }

  /// Deletes a meter and cascades deletion to all its readings, appliances,
  /// budget configs, and OR allocations atomically.
  Future<void> deleteMeterCascade(int meterId) async {
    await _inTransaction<void>((txn) async {
      await txn.delete(
        'or_appliance_allocations',
        where: 'meterId = ?',
        whereArgs: [meterId],
      );
      await txn.delete(
        'budget_configs',
        where: 'meterId = ?',
        whereArgs: [meterId],
      );
      await txn.delete(
        'appliances',
        where: 'meterId = ?',
        whereArgs: [meterId],
      );
      await txn.delete(
        'reading_records',
        where: 'meterId = ?',
        whereArgs: [meterId],
      );
      await txn.delete(
        'meters',
        where: 'id = ?',
        whereArgs: [meterId],
      );
      await txn.update(
        'app_settings',
        {'activeMeterId': null},
        where: 'id = 1 AND activeMeterId = ?',
        whereArgs: [meterId],
      );
    });
    _notifyTables(const [
      'or_appliance_allocations',
      'budget_configs',
      'appliances',
      'reading_records',
      'meters',
      'app_settings',
    ]);
  }

  /// Clears all readings, appliances, and OR allocations and resets budget
  /// config strictly for [meterId], leaving other meters untouched.
  Future<void> clearMeterData(int meterId) async {
    await _inTransaction<void>((txn) async {
      await txn.delete(
        'or_appliance_allocations',
        where: 'meterId = ?',
        whereArgs: [meterId],
      );
      await txn.delete(
        'appliances',
        where: 'meterId = ?',
        whereArgs: [meterId],
      );
      await txn.delete(
        'reading_records',
        where: 'meterId = ?',
        whereArgs: [meterId],
      );
      final updated = await txn.update(
        'budget_configs',
        {
          'monthlyCapEgp': 0.0,
          'billingCycleStartDay': 1,
          'optimizationMode': 'balanced',
          'isAutoSmartMode': 1,
          'preventiveAlert80': 1,
          'breachAlert100': 1,
        },
        where: 'meterId = ?',
        whereArgs: [meterId],
      );
      if (updated == 0) {
        await txn.insert('budget_configs', {
          'meterId': meterId,
          'monthlyCapEgp': 0.0,
          'billingCycleStartDay': 1,
          'optimizationMode': 'balanced',
          'isAutoSmartMode': 1,
          'preventiveAlert80': 1,
          'breachAlert100': 1,
        });
      }
    });
    _notifyTables(const [
      'or_appliance_allocations',
      'appliances',
      'reading_records',
      'budget_configs',
    ]);
  }

  /// Deletes readings older than 180 days when [AppSettingsEntity.keepLast6MonthsOnly] is enabled.
  Future<int> enforceSixMonthRetention() async {
    final settings = await settingsDao.getSettings();
    if (settings == null || !settings.keepLast6MonthsOnly) return 0;

    final cutoffEpochMs = DateTime.now()
        .subtract(const Duration(days: 180))
        .millisecondsSinceEpoch;
    final deletedCount = await database.delete(
      'reading_records',
      where: 'readingDate < ?',
      whereArgs: [cutoffEpochMs],
    );
    if (deletedCount > 0) {
      _notifyTables(const ['reading_records']);
    }
    return deletedCount;
  }
}
