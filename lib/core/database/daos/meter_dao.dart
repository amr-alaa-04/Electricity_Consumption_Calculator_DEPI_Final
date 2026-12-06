import 'package:floor/floor.dart';

import '../entities/meter_entity.dart';

@dao
abstract class MeterDao {
  @Query('SELECT * FROM meters ORDER BY isActive DESC, id ASC')
  Stream<List<MeterEntity>> watchAllMeters();

  @Query('SELECT * FROM meters ORDER BY isActive DESC, id ASC')
  Future<List<MeterEntity>> getAllMeters();

  @Query('SELECT * FROM meters WHERE isActive = 1 LIMIT 1')
  Stream<MeterEntity?> watchActiveMeter();

  @Query('SELECT * FROM meters WHERE isActive = 1 LIMIT 1')
  Future<MeterEntity?> getActiveMeter();

  @Query('UPDATE meters SET isActive = 0')
  Future<void> deactivateAllMeters();

  @Query('UPDATE meters SET isActive = 1 WHERE id = :id')
  Future<void> activateMeterById(int id);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int> upsertMeter(MeterEntity meter);

  @Query('DELETE FROM meters WHERE id = :id')
  Future<void> deleteMeterById(int id);
}
