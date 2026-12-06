import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/meter_reading.dart';

/// Local SQLite storage service for meter reading history and consumption metrics.
class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(docsDir.path, 'meter_readings.db');

    return openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE meter_readings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            reading_string TEXT NOT NULL,
            raw_value INTEGER NOT NULL,
            eastern_arabic TEXT NOT NULL,
            kwh_delta INTEGER NOT NULL,
            timestamp TEXT NOT NULL,
            image_path TEXT,
            confidence REAL NOT NULL
          )
        ''');
      },
    );
  }

  /// Inserts a newly verified meter reading into SQLite.
  Future<MeterReading> insertReading(MeterReading reading) async {
    final db = await database;
    final id = await db.insert(
      'meter_readings',
      reading.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return reading.copyWith(id: id);
  }

  /// Retrieves all readings sorted from newest to oldest.
  Future<List<MeterReading>> getAllReadings() async {
    final db = await database;
    final maps = await db.query(
      'meter_readings',
      orderBy: 'timestamp DESC',
    );
    return maps.map((m) => MeterReading.fromMap(m)).toList();
  }

  /// Returns the most recent reading, or null if database is empty.
  Future<MeterReading?> getLatestReading() async {
    final db = await database;
    final maps = await db.query(
      'meter_readings',
      orderBy: 'timestamp DESC',
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return MeterReading.fromMap(maps.first);
  }

  /// Calculates the kWh delta between a candidate value and the latest recorded reading.
  Future<int> calculateDelta(int currentRawValue) async {
    final latest = await getLatestReading();
    if (latest == null) return 0;
    final delta = currentRawValue - latest.rawValue;
    return delta >= 0 ? delta : 0; // Negative readings indicate rollover or misread
  }

  /// Deletes a specific reading by its SQLite ID.
  Future<int> deleteReading(int id) async {
    final db = await database;
    return db.delete('meter_readings', where: 'id = ?', whereArgs: [id]);
  }

  /// Clears all reading records.
  Future<void> clearAll() async {
    final db = await database;
    await db.delete('meter_readings');
  }
}
