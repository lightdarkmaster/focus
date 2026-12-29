import 'package:intl/intl.dart';

/// Helpers for UTC storage and local-time presentation.
abstract final class DateUtilsX {
  static final DateFormat _dateKeyFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _readableDate = DateFormat('EEEE, MMMM d');
  static final DateFormat _shortDate = DateFormat('MMM d, yyyy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _weekdayFormat = DateFormat('EEE');
  static final DateFormat _monthFormat = DateFormat('MMM');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');

  /// All timestamps are stored in UTC ISO-8601 strings.
  static String utcIso(DateTime dateTime) => dateTime.toUtc().toIso8601String();

  static DateTime parseUtc(String iso) {
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return DateTime.now().toUtc();
    return parsed.toUtc();
  }

  static DateTime? tryParseUtc(String? iso) {
    if (iso == null || iso.isEmpty) return null;
    return DateTime.tryParse(iso)?.toUtc();
  }

  /// Local calendar day key used for grouping and daily statistics.
  static String dateKey(DateTime localDateTime) =>
      _dateKeyFormat.format(localDateTime);

  static DateTime localDayFromKey(String key) {
    final parsed = DateTime.tryParse(key);
    if (parsed == null) return DateTime.now();
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  /// UTC boundary of a local calendar day (start inclusive, end exclusive).
  static DateTime utcStartOfLocalDay(DateTime localDay) =>
      DateTime(localDay.year, localDay.month, localDay.day).toUtc();

  static DateTime utcEndOfLocalDay(DateTime localDay) => DateTime(
    localDay.year,
    localDay.month,
    localDay.day,
    23,
    59,
    59,
    999,
  ).toUtc();

  static String formatReadableDate(DateTime local) =>
      _readableDate.format(local);

  static String formatShortDate(DateTime local) => _shortDate.format(local);

  static String formatTime(DateTime local) => _timeFormat.format(local);

  static String formatWeekday(DateTime local) => _weekdayFormat.format(local);

  static String formatMonth(DateTime local) => _monthFormat.format(local);

  static String formatMonthYear(DateTime local) =>
      _monthYearFormat.format(local);

  static String formatTimeRange(DateTime startLocal, DateTime endLocal) =>
      '${formatTime(startLocal)} – ${formatTime(endLocal)}';

  static String greeting(DateTime now) {
    final hour = now.hour;
    if (hour < 5) return 'Quiet night';
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    if (hour < 21) return 'Good evening';
    return 'Good night';
  }

  /// Calendar-day arithmetic; adding a Duration drifts across DST changes.
  static DateTime addDays(DateTime day, int days) =>
      DateTime(day.year, day.month, day.day + days);

  /// Monday = 1 ... Sunday = 7 (DateTime.weekday).
  static DateTime startOfWeek(DateTime localDate, int startWeekday) {
    final normalized = (startWeekday % 7 == 0) ? 7 : startWeekday;
    final offset = (localDate.weekday - normalized + 7) % 7;
    final day = DateTime(localDate.year, localDate.month, localDate.day);
    return addDays(day, -offset);
  }

  static int daysBetween(DateTime a, DateTime b) {
    final dayA = DateTime.utc(a.year, a.month, a.day);
    final dayB = DateTime.utc(b.year, b.month, b.day);
    return dayB.difference(dayA).inDays;
  }

  static List<String> dateKeysInRange(DateTime startLocal, DateTime endLocal) {
    final keys = <String>[];
    var day = DateTime(startLocal.year, startLocal.month, startLocal.day);
    final last = DateTime(endLocal.year, endLocal.month, endLocal.day);
    while (!day.isAfter(last)) {
      keys.add(dateKey(day));
      day = addDays(day, 1);
    }
    return keys;
  }

  static String formatDateKey(String key) =>
      formatShortDate(localDayFromKey(key));

  static String relativeDayLabel(String key, DateTime now) {
    final today = dateKey(now);
    if (key == today) return 'Today';
    final yesterday = dateKey(addDays(now, -1));
    if (key == yesterday) return 'Yesterday';
    return formatDateKey(key);
  }
}
