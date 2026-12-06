import 'package:floor/floor.dart';

import 'meter_entity.dart';

@Entity(
  tableName: 'appliances',
  foreignKeys: [
    ForeignKey(
      childColumns: ['meterId'],
      parentColumns: ['id'],
      entity: MeterEntity,
      onDelete: ForeignKeyAction.cascade,
    ),
  ],
  indices: [Index(value: ['meterId'])],
)
class ApplianceEntity {
  const ApplianceEntity({
    this.id,
    this.meterId = 1,
    required this.name,
    required this.category,
    required this.ratedPowerWatts,
    required this.operatingHoursPerDay,
    required this.operatingDaysPerMonth,
    required this.quantity,
    required this.userRank,
    this.voltage = 220.0,
    this.isLed = true,
    this.standbyPowerWatts,
    this.notes,
  });

  @PrimaryKey(autoGenerate: true)
  final int? id;
  final int meterId;
  final String name;
  final String category;
  final double ratedPowerWatts;
  final double operatingHoursPerDay;
  final int operatingDaysPerMonth;
  final int quantity;
  final int userRank;
  final double voltage;
  final bool isLed;
  final double? standbyPowerWatts;
  final String? notes;
}
