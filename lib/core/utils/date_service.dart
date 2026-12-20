import 'package:intl/intl.dart';

/// Service for calendar date operations and normalization.
/// Handles normalized dates without time components.
class DateService {
  static final DateFormat _isoFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayFormat = DateFormat('d MMMM yyyy', 'ru');
  static final DateFormat _shortDisplayFormat = DateFormat('d MMM', 'ru');

  /// Returns today's date normalized to UTC midnight.
  static DateTime today() {
    final now = DateTime.now();
    return DateTime.utc(now.year, now.month, now.day);
  }

  /// Normalizes any DateTime to UTC midnight (year, month, day).
  static DateTime normalize(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day);
  }

  /// Formats a DateTime as ISO date string 'YYYY-MM-DD'.
  static String formatIsoDate(DateTime date) {
    final normalized = normalize(date);
    return _isoFormat.format(normalized);
  }

  /// Parses an ISO date string 'YYYY-MM-DD' into a normalized DateTime.
  static DateTime parseIsoDate(String isoString) {
    final parsed = _isoFormat.parseStrict(isoString);
    return DateTime.utc(parsed.year, parsed.month, parsed.day);
  }

  /// Formats a DateTime for user display (e.g., '16 декабря 2023').
  static String formatDisplayDate(DateTime date) {
    return _displayFormat.format(date);
  }

  /// Formats a DateTime for short user display (e.g., '16 дек.').
  static String formatShortDisplayDate(DateTime date) {
    return _shortDisplayFormat.format(date);
  }

  /// Calculates the difference in calendar days between [from] and [to].
  /// E.g., from = 3 Dec, to = 16 Dec => 13 days.
  static int daysBetween(DateTime from, DateTime to) {
    final normFrom = normalize(from);
    final normTo = normalize(to);
    return normTo.difference(normFrom).inDays;
  }

  /// Calculates days passed from [lastCompletedDate] to [currentDate] (defaults to today).
  static int daysPassed(DateTime lastCompletedDate, {DateTime? currentDate}) {
    final now = currentDate != null ? normalize(currentDate) : today();
    final normLast = normalize(lastCompletedDate);
    final days = normToDays(normLast, now);
    return days < 0 ? 0 : days;
  }

  static int normToDays(DateTime from, DateTime to) {
    return to.difference(from).inDays;
  }
}
