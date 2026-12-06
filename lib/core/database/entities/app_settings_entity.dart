import 'package:floor/floor.dart';

@Entity(tableName: 'app_settings')
class AppSettingsEntity {
  const AppSettingsEntity({
    this.id = 1,
    this.activeMeterId,
    required this.themeMode,
    this.localeCode,
    required this.readingReminderEnabled,
    required this.tariffAlertsEnabled,
    this.keepLast6MonthsOnly = true,
  });

  @PrimaryKey()
  final int id;
  final int? activeMeterId;
  final String themeMode;
  final String? localeCode;
  final bool readingReminderEnabled;
  final bool tariffAlertsEnabled;
  final bool keepLast6MonthsOnly;
}
