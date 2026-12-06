import 'package:floor/floor.dart';

import '../entities/appliance_entity.dart';

@dao
abstract class ApplianceDao {
  @Query('SELECT * FROM appliances WHERE meterId = :meterId ORDER BY userRank ASC, id ASC')
  Stream<List<ApplianceEntity>> watchAppliancesByMeter(int meterId);

  @Query('SELECT * FROM appliances WHERE meterId = :meterId ORDER BY userRank ASC, id ASC')
  Future<List<ApplianceEntity>> getAppliancesByMeter(int meterId);

  @Query('DELETE FROM appliances WHERE meterId = :meterId')
  Future<void> deleteAppliancesByMeter(int meterId);

  @Query('SELECT * FROM appliances ORDER BY userRank ASC, id ASC')
  Stream<List<ApplianceEntity>> watchAllAppliances();

  @Query('SELECT * FROM appliances ORDER BY userRank ASC, id ASC')
  Future<List<ApplianceEntity>> getAllAppliances();

  @Query('SELECT * FROM appliances WHERE category = :category ORDER BY userRank ASC')
  Stream<List<ApplianceEntity>> watchByCategory(String category);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int> upsertAppliance(ApplianceEntity appliance);

  @delete
  Future<void> deleteAppliance(ApplianceEntity appliance);

  @Query('DELETE FROM appliances WHERE id = :id')
  Future<void> deleteApplianceById(int id);
}
