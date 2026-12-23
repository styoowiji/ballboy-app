import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final NumberFormat _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  static final DateFormat _dateFull = DateFormat('EEEE, d MMMM y', 'id_ID');
  static final DateFormat _dateShort = DateFormat('d MMM y', 'id_ID');
  static final DateFormat _dateTime = DateFormat('d MMM y, HH:mm', 'id_ID');
  static final DateFormat _timeOnly = DateFormat('HH:mm', 'id_ID');

  static String rupiah(num value) => _rupiah.format(value);

  static String dateFull(DateTime date) => _dateFull.format(date);

  static String dateShort(DateTime date) => _dateShort.format(date);

  static String dateTime(DateTime date) => '${_dateTime.format(date)} WIB';

  static String timeOnly(DateTime date) => '${_timeOnly.format(date)} WIB';

  static String scheduleRange(DateTime start, int durationHours) {
    final end = start.add(Duration(hours: durationHours));
    return '${dateShort(start)}, ${timeOnly(start)} - ${timeOnly(end)} ($durationHours jam)';
  }

  static String initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
