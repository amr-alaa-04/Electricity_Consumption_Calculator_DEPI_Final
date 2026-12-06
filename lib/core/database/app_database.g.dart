// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $AppDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $AppDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<AppDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorAppDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract databaseBuilder(String name) =>
      _$AppDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$AppDatabaseBuilder(null);
}

class _$AppDatabaseBuilder implements $AppDatabaseBuilderContract {
  _$AppDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $AppDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
  Future<AppDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$AppDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$AppDatabase extends AppDatabase {
  _$AppDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  MeterDao? _meterDaoInstance;

  ReadingDao? _readingDaoInstance;

  ApplianceDao? _applianceDaoInstance;

  TariffDao? _tariffDaoInstance;

  BudgetDao? _budgetDaoInstance;

  SettingsDao? _settingsDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 6,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `meters` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `meterNumber` TEXT NOT NULL, `label` TEXT NOT NULL, `isActive` INTEGER NOT NULL, `meterType` TEXT NOT NULL, `createdAt` INTEGER NOT NULL)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `tariff_versions` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `code` TEXT NOT NULL, `name` TEXT NOT NULL, `kind` TEXT NOT NULL, `isActive` INTEGER NOT NULL, `effectiveFrom` INTEGER)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `tariff_tiers` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `tariffVersionId` INTEGER NOT NULL, `tierNumber` INTEGER NOT NULL, `rangeStartKwh` REAL NOT NULL, `rangeEndKwh` REAL, `rateEgpPerKwh` REAL NOT NULL, `customerServiceCharge` REAL NOT NULL, FOREIGN KEY (`tariffVersionId`) REFERENCES `tariff_versions` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `reading_records` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `meterId` INTEGER NOT NULL, `tariffVersionId` INTEGER, `currentReading` REAL NOT NULL, `previousReading` REAL NOT NULL, `readingDate` INTEGER NOT NULL, `previousReadingDate` INTEGER NOT NULL, `billingCycle` TEXT NOT NULL, `consumptionDifference` REAL NOT NULL, `estimatedBillCostEgp` REAL NOT NULL, `tariffTier` INTEGER NOT NULL, `inputMethod` TEXT NOT NULL, `daysElapsed` INTEGER NOT NULL, `isBaseline` INTEGER NOT NULL, `ocrConfidencePercent` REAL, `notes` TEXT, FOREIGN KEY (`meterId`) REFERENCES `meters` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE, FOREIGN KEY (`tariffVersionId`) REFERENCES `tariff_versions` (`id`) ON UPDATE NO ACTION ON DELETE SET NULL)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `appliances` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `meterId` INTEGER NOT NULL, `name` TEXT NOT NULL, `category` TEXT NOT NULL, `ratedPowerWatts` REAL NOT NULL, `operatingHoursPerDay` REAL NOT NULL, `operatingDaysPerMonth` INTEGER NOT NULL, `quantity` INTEGER NOT NULL, `userRank` INTEGER NOT NULL, `voltage` REAL NOT NULL, `isLed` INTEGER NOT NULL, `standbyPowerWatts` REAL, `notes` TEXT, FOREIGN KEY (`meterId`) REFERENCES `meters` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `budget_configs` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `meterId` INTEGER NOT NULL, `monthlyCapEgp` REAL NOT NULL, `billingCycleStartDay` INTEGER NOT NULL, `optimizationMode` TEXT NOT NULL, `isAutoSmartMode` INTEGER NOT NULL, `preventiveAlert80` INTEGER NOT NULL, `breachAlert100` INTEGER NOT NULL, FOREIGN KEY (`meterId`) REFERENCES `meters` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `or_appliance_allocations` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `meterId` INTEGER NOT NULL, `budgetConfigId` INTEGER NOT NULL, `applianceId` INTEGER NOT NULL, `allocatedUnits` INTEGER NOT NULL, `allocatedKwh` REAL NOT NULL, `estimatedCostEgp` REAL NOT NULL, `computedAt` INTEGER NOT NULL, FOREIGN KEY (`budgetConfigId`) REFERENCES `budget_configs` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE, FOREIGN KEY (`applianceId`) REFERENCES `appliances` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `app_settings` (`id` INTEGER NOT NULL, `activeMeterId` INTEGER, `themeMode` TEXT NOT NULL, `localeCode` TEXT, `readingReminderEnabled` INTEGER NOT NULL, `tariffAlertsEnabled` INTEGER NOT NULL, `keepLast6MonthsOnly` INTEGER NOT NULL, PRIMARY KEY (`id`))');
        await database.execute(
            'CREATE UNIQUE INDEX `index_meters_meterNumber` ON `meters` (`meterNumber`)');
        await database.execute(
            'CREATE INDEX `index_tariff_tiers_tariffVersionId` ON `tariff_tiers` (`tariffVersionId`)');
        await database.execute(
            'CREATE INDEX `index_reading_records_meterId` ON `reading_records` (`meterId`)');
        await database.execute(
            'CREATE INDEX `index_reading_records_tariffVersionId` ON `reading_records` (`tariffVersionId`)');
        await database.execute(
            'CREATE INDEX `index_reading_records_readingDate` ON `reading_records` (`readingDate`)');
        await database.execute(
            'CREATE INDEX `index_appliances_meterId` ON `appliances` (`meterId`)');
        await database.execute(
            'CREATE UNIQUE INDEX `index_budget_configs_meterId` ON `budget_configs` (`meterId`)');
        await database.execute(
            'CREATE INDEX `index_or_appliance_allocations_budgetConfigId` ON `or_appliance_allocations` (`budgetConfigId`)');
        await database.execute(
            'CREATE INDEX `index_or_appliance_allocations_applianceId` ON `or_appliance_allocations` (`applianceId`)');
        await database.execute(
            'CREATE INDEX `index_or_appliance_allocations_meterId` ON `or_appliance_allocations` (`meterId`)');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  MeterDao get meterDao {
    return _meterDaoInstance ??= _$MeterDao(database, changeListener);
  }

  @override
  ReadingDao get readingDao {
    return _readingDaoInstance ??= _$ReadingDao(database, changeListener);
  }

  @override
  ApplianceDao get applianceDao {
    return _applianceDaoInstance ??= _$ApplianceDao(database, changeListener);
  }

  @override
  TariffDao get tariffDao {
    return _tariffDaoInstance ??= _$TariffDao(database, changeListener);
  }

  @override
  BudgetDao get budgetDao {
    return _budgetDaoInstance ??= _$BudgetDao(database, changeListener);
  }

  @override
  SettingsDao get settingsDao {
    return _settingsDaoInstance ??= _$SettingsDao(database, changeListener);
  }
}

class _$MeterDao extends MeterDao {
  _$MeterDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database, changeListener),
        _meterEntityInsertionAdapter = InsertionAdapter(
            database,
            'meters',
            (MeterEntity item) => <String, Object?>{
                  'id': item.id,
                  'meterNumber': item.meterNumber,
                  'label': item.label,
                  'isActive': item.isActive ? 1 : 0,
                  'meterType': item.meterType,
                  'createdAt': item.createdAt
                },
            changeListener);

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<MeterEntity> _meterEntityInsertionAdapter;

  @override
  Stream<List<MeterEntity>> watchAllMeters() {
    return _queryAdapter.queryListStream(
        'SELECT * FROM meters ORDER BY isActive DESC, id ASC',
        mapper: (Map<String, Object?> row) => MeterEntity(
            id: row['id'] as int?,
            meterNumber: row['meterNumber'] as String,
            label: row['label'] as String,
            isActive: (row['isActive'] as int) != 0,
            meterType: row['meterType'] as String,
            createdAt: row['createdAt'] as int),
        queryableName: 'meters',
        isView: false);
  }

  @override
  Future<List<MeterEntity>> getAllMeters() async {
    return _queryAdapter.queryList(
        'SELECT * FROM meters ORDER BY isActive DESC, id ASC',
        mapper: (Map<String, Object?> row) => MeterEntity(
            id: row['id'] as int?,
            meterNumber: row['meterNumber'] as String,
            label: row['label'] as String,
            isActive: (row['isActive'] as int) != 0,
            meterType: row['meterType'] as String,
            createdAt: row['createdAt'] as int));
  }

  @override
  Stream<MeterEntity?> watchActiveMeter() {
    return _queryAdapter.queryStream(
        'SELECT * FROM meters WHERE isActive = 1 LIMIT 1',
        mapper: (Map<String, Object?> row) => MeterEntity(
            id: row['id'] as int?,
            meterNumber: row['meterNumber'] as String,
            label: row['label'] as String,
            isActive: (row['isActive'] as int) != 0,
            meterType: row['meterType'] as String,
            createdAt: row['createdAt'] as int),
        queryableName: 'meters',
        isView: false);
  }

  @override
  Future<MeterEntity?> getActiveMeter() async {
    return _queryAdapter.query(
        'SELECT * FROM meters WHERE isActive = 1 LIMIT 1',
        mapper: (Map<String, Object?> row) => MeterEntity(
            id: row['id'] as int?,
            meterNumber: row['meterNumber'] as String,
            label: row['label'] as String,
            isActive: (row['isActive'] as int) != 0,
            meterType: row['meterType'] as String,
            createdAt: row['createdAt'] as int));
  }

  @override
  Future<void> deactivateAllMeters() async {
    await _queryAdapter.queryNoReturn('UPDATE meters SET isActive = 0');
  }

  @override
  Future<void> activateMeterById(int id) async {
    await _queryAdapter.queryNoReturn(
        'UPDATE meters SET isActive = 1 WHERE id = ?1',
        arguments: [id]);
  }

  @override
  Future<void> deleteMeterById(int id) async {
    await _queryAdapter
        .queryNoReturn('DELETE FROM meters WHERE id = ?1', arguments: [id]);
  }

  @override
  Future<int> upsertMeter(MeterEntity meter) {
    return _meterEntityInsertionAdapter.insertAndReturnId(
        meter, OnConflictStrategy.replace);
  }
}

class _$ReadingDao extends ReadingDao {
  _$ReadingDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database, changeListener),
        _readingRecordEntityInsertionAdapter = InsertionAdapter(
            database,
            'reading_records',
            (ReadingRecordEntity item) => <String, Object?>{
                  'id': item.id,
                  'meterId': item.meterId,
                  'tariffVersionId': item.tariffVersionId,
                  'currentReading': item.currentReading,
                  'previousReading': item.previousReading,
                  'readingDate': item.readingDate,
                  'previousReadingDate': item.previousReadingDate,
                  'billingCycle': item.billingCycle,
                  'consumptionDifference': item.consumptionDifference,
                  'estimatedBillCostEgp': item.estimatedBillCostEgp,
                  'tariffTier': item.tariffTier,
                  'inputMethod': item.inputMethod,
                  'daysElapsed': item.daysElapsed,
                  'isBaseline': item.isBaseline ? 1 : 0,
                  'ocrConfidencePercent': item.ocrConfidencePercent,
                  'notes': item.notes
                },
            changeListener),
        _readingRecordEntityUpdateAdapter = UpdateAdapter(
            database,
            'reading_records',
            ['id'],
            (ReadingRecordEntity item) => <String, Object?>{
                  'id': item.id,
                  'meterId': item.meterId,
                  'tariffVersionId': item.tariffVersionId,
                  'currentReading': item.currentReading,
                  'previousReading': item.previousReading,
                  'readingDate': item.readingDate,
                  'previousReadingDate': item.previousReadingDate,
                  'billingCycle': item.billingCycle,
                  'consumptionDifference': item.consumptionDifference,
                  'estimatedBillCostEgp': item.estimatedBillCostEgp,
                  'tariffTier': item.tariffTier,
                  'inputMethod': item.inputMethod,
                  'daysElapsed': item.daysElapsed,
                  'isBaseline': item.isBaseline ? 1 : 0,
                  'ocrConfidencePercent': item.ocrConfidencePercent,
                  'notes': item.notes
                },
            changeListener),
        _readingRecordEntityDeletionAdapter = DeletionAdapter(
            database,
            'reading_records',
            ['id'],
            (ReadingRecordEntity item) => <String, Object?>{
                  'id': item.id,
                  'meterId': item.meterId,
                  'tariffVersionId': item.tariffVersionId,
                  'currentReading': item.currentReading,
                  'previousReading': item.previousReading,
                  'readingDate': item.readingDate,
                  'previousReadingDate': item.previousReadingDate,
                  'billingCycle': item.billingCycle,
                  'consumptionDifference': item.consumptionDifference,
                  'estimatedBillCostEgp': item.estimatedBillCostEgp,
                  'tariffTier': item.tariffTier,
                  'inputMethod': item.inputMethod,
                  'daysElapsed': item.daysElapsed,
                  'isBaseline': item.isBaseline ? 1 : 0,
                  'ocrConfidencePercent': item.ocrConfidencePercent,
                  'notes': item.notes
                },
            changeListener);

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<ReadingRecordEntity>
      _readingRecordEntityInsertionAdapter;

  final UpdateAdapter<ReadingRecordEntity> _readingRecordEntityUpdateAdapter;

  final DeletionAdapter<ReadingRecordEntity>
      _readingRecordEntityDeletionAdapter;

  @override
  Stream<List<ReadingRecordEntity>> watchAllReadings() {
    return _queryAdapter.queryListStream(
        'SELECT * FROM reading_records ORDER BY readingDate DESC',
        mapper: (Map<String, Object?> row) => ReadingRecordEntity(
            id: row['id'] as int?,
            meterId: row['meterId'] as int,
            tariffVersionId: row['tariffVersionId'] as int?,
            currentReading: row['currentReading'] as double,
            previousReading: row['previousReading'] as double,
            readingDate: row['readingDate'] as int,
            previousReadingDate: row['previousReadingDate'] as int,
            billingCycle: row['billingCycle'] as String,
            consumptionDifference: row['consumptionDifference'] as double,
            estimatedBillCostEgp: row['estimatedBillCostEgp'] as double,
            tariffTier: row['tariffTier'] as int,
            inputMethod: row['inputMethod'] as String,
            daysElapsed: row['daysElapsed'] as int,
            isBaseline: (row['isBaseline'] as int) != 0,
            ocrConfidencePercent: row['ocrConfidencePercent'] as double?,
            notes: row['notes'] as String?),
        queryableName: 'reading_records',
        isView: false);
  }

  @override
  Future<List<ReadingRecordEntity>> getAllReadings() async {
    return _queryAdapter.queryList(
        'SELECT * FROM reading_records ORDER BY readingDate DESC',
        mapper: (Map<String, Object?> row) => ReadingRecordEntity(
            id: row['id'] as int?,
            meterId: row['meterId'] as int,
            tariffVersionId: row['tariffVersionId'] as int?,
            currentReading: row['currentReading'] as double,
            previousReading: row['previousReading'] as double,
            readingDate: row['readingDate'] as int,
            previousReadingDate: row['previousReadingDate'] as int,
            billingCycle: row['billingCycle'] as String,
            consumptionDifference: row['consumptionDifference'] as double,
            estimatedBillCostEgp: row['estimatedBillCostEgp'] as double,
            tariffTier: row['tariffTier'] as int,
            inputMethod: row['inputMethod'] as String,
            daysElapsed: row['daysElapsed'] as int,
            isBaseline: (row['isBaseline'] as int) != 0,
            ocrConfidencePercent: row['ocrConfidencePercent'] as double?,
            notes: row['notes'] as String?));
  }

  @override
  Stream<List<ReadingRecordEntity>> watchReadingsByMeter(int meterId) {
    return _queryAdapter.queryListStream(
        'SELECT * FROM reading_records WHERE meterId = ?1 ORDER BY readingDate DESC',
        mapper: (Map<String, Object?> row) => ReadingRecordEntity(
            id: row['id'] as int?,
            meterId: row['meterId'] as int,
            tariffVersionId: row['tariffVersionId'] as int?,
            currentReading: row['currentReading'] as double,
            previousReading: row['previousReading'] as double,
            readingDate: row['readingDate'] as int,
            previousReadingDate: row['previousReadingDate'] as int,
            billingCycle: row['billingCycle'] as String,
            consumptionDifference: row['consumptionDifference'] as double,
            estimatedBillCostEgp: row['estimatedBillCostEgp'] as double,
            tariffTier: row['tariffTier'] as int,
            inputMethod: row['inputMethod'] as String,
            daysElapsed: row['daysElapsed'] as int,
            isBaseline: (row['isBaseline'] as int) != 0,
            ocrConfidencePercent: row['ocrConfidencePercent'] as double?,
            notes: row['notes'] as String?),
        arguments: [meterId],
        queryableName: 'reading_records',
        isView: false);
  }

  @override
  Future<List<ReadingRecordEntity>> getReadingsByMeter(int meterId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM reading_records WHERE meterId = ?1 ORDER BY readingDate DESC',
        mapper: (Map<String, Object?> row) => ReadingRecordEntity(id: row['id'] as int?, meterId: row['meterId'] as int, tariffVersionId: row['tariffVersionId'] as int?, currentReading: row['currentReading'] as double, previousReading: row['previousReading'] as double, readingDate: row['readingDate'] as int, previousReadingDate: row['previousReadingDate'] as int, billingCycle: row['billingCycle'] as String, consumptionDifference: row['consumptionDifference'] as double, estimatedBillCostEgp: row['estimatedBillCostEgp'] as double, tariffTier: row['tariffTier'] as int, inputMethod: row['inputMethod'] as String, daysElapsed: row['daysElapsed'] as int, isBaseline: (row['isBaseline'] as int) != 0, ocrConfidencePercent: row['ocrConfidencePercent'] as double?, notes: row['notes'] as String?),
        arguments: [meterId]);
  }

  @override
  Future<void> deleteReadingsByMeter(int meterId) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM reading_records WHERE meterId = ?1',
        arguments: [meterId]);
  }

  @override
  Stream<List<ReadingRecordEntity>> watchReadingsByCycle(String cycle) {
    return _queryAdapter.queryListStream(
        'SELECT * FROM reading_records WHERE billingCycle = ?1 ORDER BY readingDate DESC',
        mapper: (Map<String, Object?> row) => ReadingRecordEntity(
            id: row['id'] as int?,
            meterId: row['meterId'] as int,
            tariffVersionId: row['tariffVersionId'] as int?,
            currentReading: row['currentReading'] as double,
            previousReading: row['previousReading'] as double,
            readingDate: row['readingDate'] as int,
            previousReadingDate: row['previousReadingDate'] as int,
            billingCycle: row['billingCycle'] as String,
            consumptionDifference: row['consumptionDifference'] as double,
            estimatedBillCostEgp: row['estimatedBillCostEgp'] as double,
            tariffTier: row['tariffTier'] as int,
            inputMethod: row['inputMethod'] as String,
            daysElapsed: row['daysElapsed'] as int,
            isBaseline: (row['isBaseline'] as int) != 0,
            ocrConfidencePercent: row['ocrConfidencePercent'] as double?,
            notes: row['notes'] as String?),
        arguments: [cycle],
        queryableName: 'reading_records',
        isView: false);
  }

  @override
  Future<void> deleteReadingById(int id) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM reading_records WHERE id = ?1',
        arguments: [id]);
  }

  @override
  Future<int?> deleteReadingsOlderThan(int cutoffEpochMs) async {
    return _queryAdapter.query(
        'DELETE FROM reading_records WHERE readingDate < ?1',
        mapper: (Map<String, Object?> row) => row.values.first as int,
        arguments: [cutoffEpochMs]);
  }

  @override
  Future<int> insertReading(ReadingRecordEntity reading) {
    return _readingRecordEntityInsertionAdapter.insertAndReturnId(
        reading, OnConflictStrategy.abort);
  }

  @override
  Future<void> updateReading(ReadingRecordEntity reading) async {
    await _readingRecordEntityUpdateAdapter.update(
        reading, OnConflictStrategy.abort);
  }

  @override
  Future<void> deleteReading(ReadingRecordEntity reading) async {
    await _readingRecordEntityDeletionAdapter.delete(reading);
  }
}

class _$ApplianceDao extends ApplianceDao {
  _$ApplianceDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database, changeListener),
        _applianceEntityInsertionAdapter = InsertionAdapter(
            database,
            'appliances',
            (ApplianceEntity item) => <String, Object?>{
                  'id': item.id,
                  'meterId': item.meterId,
                  'name': item.name,
                  'category': item.category,
                  'ratedPowerWatts': item.ratedPowerWatts,
                  'operatingHoursPerDay': item.operatingHoursPerDay,
                  'operatingDaysPerMonth': item.operatingDaysPerMonth,
                  'quantity': item.quantity,
                  'userRank': item.userRank,
                  'voltage': item.voltage,
                  'isLed': item.isLed ? 1 : 0,
                  'standbyPowerWatts': item.standbyPowerWatts,
                  'notes': item.notes
                },
            changeListener),
        _applianceEntityDeletionAdapter = DeletionAdapter(
            database,
            'appliances',
            ['id'],
            (ApplianceEntity item) => <String, Object?>{
                  'id': item.id,
                  'meterId': item.meterId,
                  'name': item.name,
                  'category': item.category,
                  'ratedPowerWatts': item.ratedPowerWatts,
                  'operatingHoursPerDay': item.operatingHoursPerDay,
                  'operatingDaysPerMonth': item.operatingDaysPerMonth,
                  'quantity': item.quantity,
                  'userRank': item.userRank,
                  'voltage': item.voltage,
                  'isLed': item.isLed ? 1 : 0,
                  'standbyPowerWatts': item.standbyPowerWatts,
                  'notes': item.notes
                },
            changeListener);

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<ApplianceEntity> _applianceEntityInsertionAdapter;

  final DeletionAdapter<ApplianceEntity> _applianceEntityDeletionAdapter;

  @override
  Stream<List<ApplianceEntity>> watchAppliancesByMeter(int meterId) {
    return _queryAdapter.queryListStream(
        'SELECT * FROM appliances WHERE meterId = ?1 ORDER BY userRank ASC, id ASC',
        mapper: (Map<String, Object?> row) => ApplianceEntity(
            id: row['id'] as int?,
            meterId: row['meterId'] as int,
            name: row['name'] as String,
            category: row['category'] as String,
            ratedPowerWatts: row['ratedPowerWatts'] as double,
            operatingHoursPerDay: row['operatingHoursPerDay'] as double,
            operatingDaysPerMonth: row['operatingDaysPerMonth'] as int,
            quantity: row['quantity'] as int,
            userRank: row['userRank'] as int,
            voltage: row['voltage'] as double,
            isLed: (row['isLed'] as int) != 0,
            standbyPowerWatts: row['standbyPowerWatts'] as double?,
            notes: row['notes'] as String?),
        arguments: [meterId],
        queryableName: 'appliances',
        isView: false);
  }

  @override
  Future<List<ApplianceEntity>> getAppliancesByMeter(int meterId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM appliances WHERE meterId = ?1 ORDER BY userRank ASC, id ASC',
        mapper: (Map<String, Object?> row) => ApplianceEntity(id: row['id'] as int?, meterId: row['meterId'] as int, name: row['name'] as String, category: row['category'] as String, ratedPowerWatts: row['ratedPowerWatts'] as double, operatingHoursPerDay: row['operatingHoursPerDay'] as double, operatingDaysPerMonth: row['operatingDaysPerMonth'] as int, quantity: row['quantity'] as int, userRank: row['userRank'] as int, voltage: row['voltage'] as double, isLed: (row['isLed'] as int) != 0, standbyPowerWatts: row['standbyPowerWatts'] as double?, notes: row['notes'] as String?),
        arguments: [meterId]);
  }

  @override
  Future<void> deleteAppliancesByMeter(int meterId) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM appliances WHERE meterId = ?1',
        arguments: [meterId]);
  }

  @override
  Stream<List<ApplianceEntity>> watchAllAppliances() {
    return _queryAdapter.queryListStream(
        'SELECT * FROM appliances ORDER BY userRank ASC, id ASC',
        mapper: (Map<String, Object?> row) => ApplianceEntity(
            id: row['id'] as int?,
            meterId: row['meterId'] as int,
            name: row['name'] as String,
            category: row['category'] as String,
            ratedPowerWatts: row['ratedPowerWatts'] as double,
            operatingHoursPerDay: row['operatingHoursPerDay'] as double,
            operatingDaysPerMonth: row['operatingDaysPerMonth'] as int,
            quantity: row['quantity'] as int,
            userRank: row['userRank'] as int,
            voltage: row['voltage'] as double,
            isLed: (row['isLed'] as int) != 0,
            standbyPowerWatts: row['standbyPowerWatts'] as double?,
            notes: row['notes'] as String?),
        queryableName: 'appliances',
        isView: false);
  }

  @override
  Future<List<ApplianceEntity>> getAllAppliances() async {
    return _queryAdapter.queryList(
        'SELECT * FROM appliances ORDER BY userRank ASC, id ASC',
        mapper: (Map<String, Object?> row) => ApplianceEntity(
            id: row['id'] as int?,
            meterId: row['meterId'] as int,
            name: row['name'] as String,
            category: row['category'] as String,
            ratedPowerWatts: row['ratedPowerWatts'] as double,
            operatingHoursPerDay: row['operatingHoursPerDay'] as double,
            operatingDaysPerMonth: row['operatingDaysPerMonth'] as int,
            quantity: row['quantity'] as int,
            userRank: row['userRank'] as int,
            voltage: row['voltage'] as double,
            isLed: (row['isLed'] as int) != 0,
            standbyPowerWatts: row['standbyPowerWatts'] as double?,
            notes: row['notes'] as String?));
  }

  @override
  Stream<List<ApplianceEntity>> watchByCategory(String category) {
    return _queryAdapter.queryListStream(
        'SELECT * FROM appliances WHERE category = ?1 ORDER BY userRank ASC',
        mapper: (Map<String, Object?> row) => ApplianceEntity(
            id: row['id'] as int?,
            meterId: row['meterId'] as int,
            name: row['name'] as String,
            category: row['category'] as String,
            ratedPowerWatts: row['ratedPowerWatts'] as double,
            operatingHoursPerDay: row['operatingHoursPerDay'] as double,
            operatingDaysPerMonth: row['operatingDaysPerMonth'] as int,
            quantity: row['quantity'] as int,
            userRank: row['userRank'] as int,
            voltage: row['voltage'] as double,
            isLed: (row['isLed'] as int) != 0,
            standbyPowerWatts: row['standbyPowerWatts'] as double?,
            notes: row['notes'] as String?),
        arguments: [category],
        queryableName: 'appliances',
        isView: false);
  }

  @override
  Future<void> deleteApplianceById(int id) async {
    await _queryAdapter
        .queryNoReturn('DELETE FROM appliances WHERE id = ?1', arguments: [id]);
  }

  @override
  Future<int> upsertAppliance(ApplianceEntity appliance) {
    return _applianceEntityInsertionAdapter.insertAndReturnId(
        appliance, OnConflictStrategy.replace);
  }

  @override
  Future<void> deleteAppliance(ApplianceEntity appliance) async {
    await _applianceEntityDeletionAdapter.delete(appliance);
  }
}

class _$TariffDao extends TariffDao {
  _$TariffDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database, changeListener),
        _tariffVersionEntityInsertionAdapter = InsertionAdapter(
            database,
            'tariff_versions',
            (TariffVersionEntity item) => <String, Object?>{
                  'id': item.id,
                  'code': item.code,
                  'name': item.name,
                  'kind': item.kind,
                  'isActive': item.isActive ? 1 : 0,
                  'effectiveFrom': item.effectiveFrom
                },
            changeListener),
        _tariffTierEntityInsertionAdapter = InsertionAdapter(
            database,
            'tariff_tiers',
            (TariffTierEntity item) => <String, Object?>{
                  'id': item.id,
                  'tariffVersionId': item.tariffVersionId,
                  'tierNumber': item.tierNumber,
                  'rangeStartKwh': item.rangeStartKwh,
                  'rangeEndKwh': item.rangeEndKwh,
                  'rateEgpPerKwh': item.rateEgpPerKwh,
                  'customerServiceCharge': item.customerServiceCharge
                },
            changeListener);

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<TariffVersionEntity>
      _tariffVersionEntityInsertionAdapter;

  final InsertionAdapter<TariffTierEntity> _tariffTierEntityInsertionAdapter;

  @override
  Stream<List<TariffVersionEntity>> watchTariffVersions() {
    return _queryAdapter.queryListStream(
        'SELECT * FROM tariff_versions ORDER BY isActive DESC, id DESC',
        mapper: (Map<String, Object?> row) => TariffVersionEntity(
            id: row['id'] as int?,
            code: row['code'] as String,
            name: row['name'] as String,
            kind: row['kind'] as String,
            isActive: (row['isActive'] as int) != 0,
            effectiveFrom: row['effectiveFrom'] as int?),
        queryableName: 'tariff_versions',
        isView: false);
  }

  @override
  Future<List<TariffVersionEntity>> getTariffVersions() async {
    return _queryAdapter.queryList(
        'SELECT * FROM tariff_versions ORDER BY isActive DESC, id DESC',
        mapper: (Map<String, Object?> row) => TariffVersionEntity(
            id: row['id'] as int?,
            code: row['code'] as String,
            name: row['name'] as String,
            kind: row['kind'] as String,
            isActive: (row['isActive'] as int) != 0,
            effectiveFrom: row['effectiveFrom'] as int?));
  }

  @override
  Stream<List<TariffTierEntity>> watchTiersForVersion(int versionId) {
    return _queryAdapter.queryListStream(
        'SELECT * FROM tariff_tiers WHERE tariffVersionId = ?1 ORDER BY tierNumber ASC',
        mapper: (Map<String, Object?> row) => TariffTierEntity(
            id: row['id'] as int?,
            tariffVersionId: row['tariffVersionId'] as int,
            tierNumber: row['tierNumber'] as int,
            rangeStartKwh: row['rangeStartKwh'] as double,
            rangeEndKwh: row['rangeEndKwh'] as double?,
            rateEgpPerKwh: row['rateEgpPerKwh'] as double,
            customerServiceCharge: row['customerServiceCharge'] as double),
        arguments: [versionId],
        queryableName: 'tariff_tiers',
        isView: false);
  }

  @override
  Future<List<TariffTierEntity>> getTiersForVersion(int versionId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM tariff_tiers WHERE tariffVersionId = ?1 ORDER BY tierNumber ASC',
        mapper: (Map<String, Object?> row) => TariffTierEntity(id: row['id'] as int?, tariffVersionId: row['tariffVersionId'] as int, tierNumber: row['tierNumber'] as int, rangeStartKwh: row['rangeStartKwh'] as double, rangeEndKwh: row['rangeEndKwh'] as double?, rateEgpPerKwh: row['rateEgpPerKwh'] as double, customerServiceCharge: row['customerServiceCharge'] as double),
        arguments: [versionId]);
  }

  @override
  Future<int> insertTariffVersion(TariffVersionEntity version) {
    return _tariffVersionEntityInsertionAdapter.insertAndReturnId(
        version, OnConflictStrategy.abort);
  }

  @override
  Future<void> insertTiers(List<TariffTierEntity> tiers) async {
    await _tariffTierEntityInsertionAdapter.insertList(
        tiers, OnConflictStrategy.replace);
  }
}

class _$BudgetDao extends BudgetDao {
  _$BudgetDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database, changeListener),
        _budgetConfigEntityInsertionAdapter = InsertionAdapter(
            database,
            'budget_configs',
            (BudgetConfigEntity item) => <String, Object?>{
                  'id': item.id,
                  'meterId': item.meterId,
                  'monthlyCapEgp': item.monthlyCapEgp,
                  'billingCycleStartDay': item.billingCycleStartDay,
                  'optimizationMode': item.optimizationMode,
                  'isAutoSmartMode': item.isAutoSmartMode ? 1 : 0,
                  'preventiveAlert80': item.preventiveAlert80 ? 1 : 0,
                  'breachAlert100': item.breachAlert100 ? 1 : 0
                },
            changeListener),
        _orAllocationEntityInsertionAdapter = InsertionAdapter(
            database,
            'or_appliance_allocations',
            (OrAllocationEntity item) => <String, Object?>{
                  'id': item.id,
                  'meterId': item.meterId,
                  'budgetConfigId': item.budgetConfigId,
                  'applianceId': item.applianceId,
                  'allocatedUnits': item.allocatedUnits,
                  'allocatedKwh': item.allocatedKwh,
                  'estimatedCostEgp': item.estimatedCostEgp,
                  'computedAt': item.computedAt
                },
            changeListener);

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<BudgetConfigEntity>
      _budgetConfigEntityInsertionAdapter;

  final InsertionAdapter<OrAllocationEntity>
      _orAllocationEntityInsertionAdapter;

  @override
  Stream<BudgetConfigEntity?> watchBudgetForMeter(int meterId) {
    return _queryAdapter.queryStream(
        'SELECT * FROM budget_configs WHERE meterId = ?1 LIMIT 1',
        mapper: (Map<String, Object?> row) => BudgetConfigEntity(
            id: row['id'] as int?,
            meterId: row['meterId'] as int,
            monthlyCapEgp: row['monthlyCapEgp'] as double,
            billingCycleStartDay: row['billingCycleStartDay'] as int,
            optimizationMode: row['optimizationMode'] as String,
            isAutoSmartMode: (row['isAutoSmartMode'] as int) != 0,
            preventiveAlert80: (row['preventiveAlert80'] as int) != 0,
            breachAlert100: (row['breachAlert100'] as int) != 0),
        arguments: [meterId],
        queryableName: 'budget_configs',
        isView: false);
  }

  @override
  Future<BudgetConfigEntity?> getBudgetForMeter(int meterId) async {
    return _queryAdapter.query(
        'SELECT * FROM budget_configs WHERE meterId = ?1 LIMIT 1',
        mapper: (Map<String, Object?> row) => BudgetConfigEntity(
            id: row['id'] as int?,
            meterId: row['meterId'] as int,
            monthlyCapEgp: row['monthlyCapEgp'] as double,
            billingCycleStartDay: row['billingCycleStartDay'] as int,
            optimizationMode: row['optimizationMode'] as String,
            isAutoSmartMode: (row['isAutoSmartMode'] as int) != 0,
            preventiveAlert80: (row['preventiveAlert80'] as int) != 0,
            breachAlert100: (row['breachAlert100'] as int) != 0),
        arguments: [meterId]);
  }

  @override
  Stream<List<OrAllocationEntity>> watchAllocations(int configId) {
    return _queryAdapter.queryListStream(
        'SELECT * FROM or_appliance_allocations WHERE budgetConfigId = ?1',
        mapper: (Map<String, Object?> row) => OrAllocationEntity(
            id: row['id'] as int?,
            meterId: row['meterId'] as int,
            budgetConfigId: row['budgetConfigId'] as int,
            applianceId: row['applianceId'] as int,
            allocatedUnits: row['allocatedUnits'] as int,
            allocatedKwh: row['allocatedKwh'] as double,
            estimatedCostEgp: row['estimatedCostEgp'] as double,
            computedAt: row['computedAt'] as int),
        arguments: [configId],
        queryableName: 'or_appliance_allocations',
        isView: false);
  }

  @override
  Stream<List<OrAllocationEntity>> watchAllocationsByMeter(int meterId) {
    return _queryAdapter.queryListStream(
        'SELECT * FROM or_appliance_allocations WHERE meterId = ?1',
        mapper: (Map<String, Object?> row) => OrAllocationEntity(
            id: row['id'] as int?,
            meterId: row['meterId'] as int,
            budgetConfigId: row['budgetConfigId'] as int,
            applianceId: row['applianceId'] as int,
            allocatedUnits: row['allocatedUnits'] as int,
            allocatedKwh: row['allocatedKwh'] as double,
            estimatedCostEgp: row['estimatedCostEgp'] as double,
            computedAt: row['computedAt'] as int),
        arguments: [meterId],
        queryableName: 'or_appliance_allocations',
        isView: false);
  }

  @override
  Future<void> clearAllocations(int configId) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM or_appliance_allocations WHERE budgetConfigId = ?1',
        arguments: [configId]);
  }

  @override
  Future<void> clearAllocationsByMeter(int meterId) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM or_appliance_allocations WHERE meterId = ?1',
        arguments: [meterId]);
  }

  @override
  Future<int> upsertBudgetConfig(BudgetConfigEntity config) {
    return _budgetConfigEntityInsertionAdapter.insertAndReturnId(
        config, OnConflictStrategy.replace);
  }

  @override
  Future<void> insertAllocations(List<OrAllocationEntity> allocations) async {
    await _orAllocationEntityInsertionAdapter.insertList(
        allocations, OnConflictStrategy.replace);
  }
}

class _$SettingsDao extends SettingsDao {
  _$SettingsDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database, changeListener),
        _appSettingsEntityInsertionAdapter = InsertionAdapter(
            database,
            'app_settings',
            (AppSettingsEntity item) => <String, Object?>{
                  'id': item.id,
                  'activeMeterId': item.activeMeterId,
                  'themeMode': item.themeMode,
                  'localeCode': item.localeCode,
                  'readingReminderEnabled': item.readingReminderEnabled ? 1 : 0,
                  'tariffAlertsEnabled': item.tariffAlertsEnabled ? 1 : 0,
                  'keepLast6MonthsOnly': item.keepLast6MonthsOnly ? 1 : 0
                },
            changeListener);

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<AppSettingsEntity> _appSettingsEntityInsertionAdapter;

  @override
  Stream<AppSettingsEntity?> watchSettings() {
    return _queryAdapter.queryStream('SELECT * FROM app_settings WHERE id = 1',
        mapper: (Map<String, Object?> row) => AppSettingsEntity(
            id: row['id'] as int,
            activeMeterId: row['activeMeterId'] as int?,
            themeMode: row['themeMode'] as String,
            localeCode: row['localeCode'] as String?,
            readingReminderEnabled: (row['readingReminderEnabled'] as int) != 0,
            tariffAlertsEnabled: (row['tariffAlertsEnabled'] as int) != 0,
            keepLast6MonthsOnly: (row['keepLast6MonthsOnly'] as int) != 0),
        queryableName: 'app_settings',
        isView: false);
  }

  @override
  Future<AppSettingsEntity?> getSettings() async {
    return _queryAdapter.query('SELECT * FROM app_settings WHERE id = 1',
        mapper: (Map<String, Object?> row) => AppSettingsEntity(
            id: row['id'] as int,
            activeMeterId: row['activeMeterId'] as int?,
            themeMode: row['themeMode'] as String,
            localeCode: row['localeCode'] as String?,
            readingReminderEnabled: (row['readingReminderEnabled'] as int) != 0,
            tariffAlertsEnabled: (row['tariffAlertsEnabled'] as int) != 0,
            keepLast6MonthsOnly: (row['keepLast6MonthsOnly'] as int) != 0));
  }

  @override
  Future<void> upsertSettings(AppSettingsEntity settings) async {
    await _appSettingsEntityInsertionAdapter.insert(
        settings, OnConflictStrategy.replace);
  }
}

// ignore_for_file: unused_element
final _dateTimeConverter = DateTimeConverter();
