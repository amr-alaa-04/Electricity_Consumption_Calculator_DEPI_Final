import 'package:floor/floor.dart';

@Entity(
  tableName: 'meters',
  indices: [Index(value: ['meterNumber'], unique: true)],
)
class MeterEntity {
  const MeterEntity({
    this.id,
    required this.meterNumber,
    required this.label,
    required this.isActive,
    this.meterType = 'Digital',
    this.createdAt = 0,
  });

  @PrimaryKey(autoGenerate: true)
  final int? id;
  final String meterNumber;
  final String label;
  final bool isActive;
  final String meterType;
  final int createdAt;
}
