import 'package:floor/floor.dart';

import 'appliance_entity.dart';
import 'budget_config_entity.dart';

@Entity(
  tableName: 'or_appliance_allocations',
  foreignKeys: [
    ForeignKey(
      childColumns: ['budgetConfigId'],
      parentColumns: ['id'],
      entity: BudgetConfigEntity,
      onDelete: ForeignKeyAction.cascade,
    ),
    ForeignKey(
      childColumns: ['applianceId'],
      parentColumns: ['id'],
      entity: ApplianceEntity,
      onDelete: ForeignKeyAction.cascade,
    ),
  ],
  indices: [
    Index(value: ['budgetConfigId']),
    Index(value: ['applianceId']),
    Index(value: ['meterId']),
  ],
)
class OrAllocationEntity {
  const OrAllocationEntity({
    this.id,
    this.meterId = 1,
    required this.budgetConfigId,
    required this.applianceId,
    required this.allocatedUnits,
    required this.allocatedKwh,
    required this.estimatedCostEgp,
    required this.computedAt,
  });

  @PrimaryKey(autoGenerate: true)
  final int? id;
  final int meterId;
  final int budgetConfigId;
  final int applianceId;
  final int allocatedUnits;
  final double allocatedKwh;
  final double estimatedCostEgp;
  final int computedAt;
}
