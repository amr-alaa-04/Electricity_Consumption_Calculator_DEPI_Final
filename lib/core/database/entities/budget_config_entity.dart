import 'package:floor/floor.dart';

import 'meter_entity.dart';

@Entity(
  tableName: 'budget_configs',
  foreignKeys: [
    ForeignKey(
      childColumns: ['meterId'],
      parentColumns: ['id'],
      entity: MeterEntity,
      onDelete: ForeignKeyAction.cascade,
    ),
  ],
  indices: [Index(value: ['meterId'], unique: true)],
)
class BudgetConfigEntity {
  const BudgetConfigEntity({
    this.id,
    required this.meterId,
    required this.monthlyCapEgp,
    required this.billingCycleStartDay,
    required this.optimizationMode,
    required this.isAutoSmartMode,
    required this.preventiveAlert80,
    required this.breachAlert100,
  });

  @PrimaryKey(autoGenerate: true)
  final int? id;
  final int meterId;
  final double monthlyCapEgp;
  final int billingCycleStartDay;
  final String optimizationMode;
  final bool isAutoSmartMode;
  final bool preventiveAlert80;
  final bool breachAlert100;
}
