import 'package:drift/drift.dart';
import '../../utils/date_service.dart';

/// Drift TypeConverter for handling ISO date strings ('yyyy-MM-DD') as normalized DateTime objects.
class LocalDateConverter extends TypeConverter<DateTime, String> {
  const LocalDateConverter();

  @override
  DateTime fromSql(String fromDb) {
    return DateService.parseIsoDate(fromDb);
  }

  @override
  String toSql(DateTime value) {
    return DateService.formatIsoDate(value);
  }
}
