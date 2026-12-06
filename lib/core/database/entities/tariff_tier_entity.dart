import 'package:floor/floor.dart';

import 'tariff_version_entity.dart';

@Entity(
  tableName: 'tariff_tiers',
  foreignKeys: [
    ForeignKey(
      childColumns: ['tariffVersionId'],
      parentColumns: ['id'],
      entity: TariffVersionEntity,
      onDelete: ForeignKeyAction.cascade,
    ),
  ],
  indices: [Index(value: ['tariffVersionId'])],
)
class TariffTierEntity {
  const TariffTierEntity({
    this.id,
    required this.tariffVersionId,
    required this.tierNumber,
    required this.rangeStartKwh,
    this.rangeEndKwh,
    required this.rateEgpPerKwh,
    required this.customerServiceCharge,
  });

  @PrimaryKey(autoGenerate: true)
  final int? id;
  final int tariffVersionId;
  final int tierNumber;
  final double rangeStartKwh;
  final double? rangeEndKwh;
  final double rateEgpPerKwh;
  final double customerServiceCharge;
}
