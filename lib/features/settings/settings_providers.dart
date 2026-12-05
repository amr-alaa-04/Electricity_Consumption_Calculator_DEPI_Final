import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/datasources/settings_demo_data_source.dart';
import 'data/repositories/demo_settings_repository.dart';
import 'domain/entities/settings_dashboard_data.dart';
import 'domain/repositories/settings_repository.dart';

final settingsDemoDataSourceProvider = Provider<SettingsDemoDataSource>(
  (ref) => const SettingsDemoDataSource(),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => DemoSettingsRepository(
    dataSource: ref.watch(settingsDemoDataSourceProvider),
  ),
);

final settingsDashboardDataProvider = FutureProvider<SettingsDashboardData>(
  (ref) => ref.watch(settingsRepositoryProvider).getDashboardData(),
);
