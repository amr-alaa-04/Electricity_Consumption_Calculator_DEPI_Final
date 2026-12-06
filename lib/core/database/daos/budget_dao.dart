import 'package:floor/floor.dart';

import '../entities/budget_config_entity.dart';
import '../entities/or_allocation_entity.dart';

@dao
abstract class BudgetDao {
  @Query('SELECT * FROM budget_configs WHERE meterId = :meterId LIMIT 1')
  Stream<BudgetConfigEntity?> watchBudgetForMeter(int meterId);

  @Query('SELECT * FROM budget_configs WHERE meterId = :meterId LIMIT 1')
  Future<BudgetConfigEntity?> getBudgetForMeter(int meterId);

  @Query('SELECT * FROM or_appliance_allocations WHERE budgetConfigId = :configId')
  Stream<List<OrAllocationEntity>> watchAllocations(int configId);

  @Query('SELECT * FROM or_appliance_allocations WHERE meterId = :meterId')
  Stream<List<OrAllocationEntity>> watchAllocationsByMeter(int meterId);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int> upsertBudgetConfig(BudgetConfigEntity config);

  @Query('DELETE FROM or_appliance_allocations WHERE budgetConfigId = :configId')
  Future<void> clearAllocations(int configId);

  @Query('DELETE FROM or_appliance_allocations WHERE meterId = :meterId')
  Future<void> clearAllocationsByMeter(int meterId);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAllocations(List<OrAllocationEntity> allocations);
}
