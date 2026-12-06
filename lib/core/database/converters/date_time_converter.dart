import 'package:floor/floor.dart';

/// Converts [DateTime] values to/from Unix epoch milliseconds for SQLite storage.
class DateTimeConverter extends TypeConverter<DateTime, int> {
  @override
  DateTime decode(int databaseValue) =>
      DateTime.fromMillisecondsSinceEpoch(databaseValue);

  @override
  int encode(DateTime value) => value.millisecondsSinceEpoch;
}
