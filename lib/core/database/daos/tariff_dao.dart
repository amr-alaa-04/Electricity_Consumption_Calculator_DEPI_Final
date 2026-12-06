import 'package:floor/floor.dart';

import '../entities/tariff_tier_entity.dart';
import '../entities/tariff_version_entity.dart';

@dao
abstract class TariffDao {
  @Query('SELECT * FROM tariff_versions ORDER BY isActive DESC, id DESC')
  Stream<List<TariffVersionEntity>> watchTariffVersions();

  @Query('SELECT * FROM tariff_versions ORDER BY isActive DESC, id DESC')
  Future<List<TariffVersionEntity>> getTariffVersions();

  @Query('SELECT * FROM tariff_tiers WHERE tariffVersionId = :versionId ORDER BY tierNumber ASC')
  Stream<List<TariffTierEntity>> watchTiersForVersion(int versionId);

  @Query('SELECT * FROM tariff_tiers WHERE tariffVersionId = :versionId ORDER BY tierNumber ASC')
  Future<List<TariffTierEntity>> getTiersForVersion(int versionId);

  @insert
  Future<int> insertTariffVersion(TariffVersionEntity version);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertTiers(List<TariffTierEntity> tiers);
}
