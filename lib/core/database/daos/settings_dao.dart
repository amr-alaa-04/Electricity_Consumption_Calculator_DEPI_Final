import 'package:floor/floor.dart';

import '../entities/app_settings_entity.dart';

@dao
abstract class SettingsDao {
  @Query('SELECT * FROM app_settings WHERE id = 1')
  Stream<AppSettingsEntity?> watchSettings();

  @Query('SELECT * FROM app_settings WHERE id = 1')
  Future<AppSettingsEntity?> getSettings();

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> upsertSettings(AppSettingsEntity settings);
}
