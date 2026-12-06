import 'package:floor/floor.dart';

import 'meter_entity.dart';
import 'tariff_version_entity.dart';

@Entity(
  tableName: 'reading_records',
  foreignKeys: [
    ForeignKey(
      childColumns: ['meterId'],
      parentColumns: ['id'],
      entity: MeterEntity,
      onDelete: ForeignKeyAction.cascade,
    ),
    ForeignKey(
      childColumns: ['tariffVersionId'],
      parentColumns: ['id'],
      entity: TariffVersionEntity,
      onDelete: ForeignKeyAction.setNull,
    ),
  ],
  indices: [
    Index(value: ['meterId']),
    Index(value: ['tariffVersionId']),
    Index(value: ['readingDate']),
  ],
)
class ReadingRecordEntity {
  const ReadingRecordEntity({
    this.id,
    required this.meterId,
    this.tariffVersionId,
    required this.currentReading,
    required this.previousReading,
    required this.readingDate,
    required this.previousReadingDate,
    required this.billingCycle,
    required this.consumptionDifference,
    required this.estimatedBillCostEgp,
    required this.tariffTier,
    required this.inputMethod,
    this.daysElapsed = 0,
    this.isBaseline = false,
    this.ocrConfidencePercent,
    this.notes,
  });

  @PrimaryKey(autoGenerate: true)
  final int? id;
  final int meterId;
  final int? tariffVersionId;
  final double currentReading;
  final double previousReading;
  final int readingDate;
  final int previousReadingDate;
  final String billingCycle;
  final double consumptionDifference;
  final double estimatedBillCostEgp;
  final int tariffTier;
  final String inputMethod;
  final int daysElapsed;
  final bool isBaseline;
  final double? ocrConfidencePercent;
  final String? notes;
}
