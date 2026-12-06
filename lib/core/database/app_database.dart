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
              'UPDATE or_appliance_allocations SET meterId = COALESCE((SELECT id FROM meters WHERE isActive = 1 LIMIT 1), (SELECT id FROM meters LIMIT 1), 1)',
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

  /// Clears all user-entered readings, appliances, and OR allocations while
  /// preserving reference Egyptian tariff tiers and app settings.
  Future<void> clearAllUserData() async {
    await database.delete('or_appliance_allocations');
    await database.delete('reading_records');
    await database.delete('appliances');
    final meter = await meterDao.getActiveMeter();
    if (meter != null && meter.id != null) {
      await budgetDao.upsertBudgetConfig(
        BudgetConfigEntity(
          id: (await budgetDao.getBudgetForMeter(meter.id!))?.id,
          meterId: meter.id!,
          monthlyCapEgp: 0.0,
          billingCycleStartDay: 1,
          optimizationMode: 'balanced',
          isAutoSmartMode: true,
          preventiveAlert80: true,
          breachAlert100: true,
        ),
      );
    }
  }

  /// Deletes a meter and cascades deletion to all its readings, appliances,
  /// budget configs, and OR allocations.
  Future<void> deleteMeterCascade(int meterId) async {
    await budgetDao.clearAllocationsByMeter(meterId);
    await database.delete(
      'budget_configs',
      where: 'meterId = ?',
      whereArgs: [meterId],
    );
    await applianceDao.deleteAppliancesByMeter(meterId);
    await readingDao.deleteReadingsByMeter(meterId);
    await meterDao.deleteMeterById(meterId);
  }

  /// Clears all readings, appliances, and OR allocations and resets budget
  /// config strictly for [meterId], leaving other meters untouched.
  Future<void> clearMeterData(int meterId) async {
    await budgetDao.clearAllocationsByMeter(meterId);
    await applianceDao.deleteAppliancesByMeter(meterId);
    await readingDao.deleteReadingsByMeter(meterId);
    final existingBudget = await budgetDao.getBudgetForMeter(meterId);
    await budgetDao.upsertBudgetConfig(
      BudgetConfigEntity(
        id: existingBudget?.id,
        meterId: meterId,
        monthlyCapEgp: 0.0,
        billingCycleStartDay: 1,
        optimizationMode: 'balanced',
        isAutoSmartMode: true,
        preventiveAlert80: true,
        breachAlert100: true,
      ),
    );
  }

  /// Deletes readings older than 180 days when [AppSettingsEntity.keepLast6MonthsOnly] is enabled.
  Future<int> enforceSixMonthRetention() async {
    final settings = await settingsDao.getSettings();
    if (settings == null || !settings.keepLast6MonthsOnly) return 0;

    final cutoffEpochMs = DateTime.now()
        .subtract(const Duration(days: 180))
        .millisecondsSinceEpoch;
    return (await readingDao.deleteReadingsOlderThan(cutoffEpochMs)) ?? 0;
  }
}
