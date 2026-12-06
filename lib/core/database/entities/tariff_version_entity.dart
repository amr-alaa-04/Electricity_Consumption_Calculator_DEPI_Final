import 'package:floor/floor.dart';

@Entity(tableName: 'tariff_versions')
class TariffVersionEntity {
  const TariffVersionEntity({
    this.id,
    required this.code,
    required this.name,
    required this.kind,
    required this.isActive,
    this.effectiveFrom,
  });

  @PrimaryKey(autoGenerate: true)
  final int? id;
  final String code;
  final String name;
  final String kind;
  final bool isActive;
  final int? effectiveFrom;
}
