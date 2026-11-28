import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final _fmt = DateFormat('dd MMM yyyy');
  static final _short = DateFormat('dd MMM');
  static final _full = DateFormat('EEE, dd MMM yyyy');

  static String format(DateTime date) => _fmt.format(date);
  static String formatShort(DateTime date) => _short.format(date);
  static String formatFull(DateTime date) => _full.format(date);

  static bool isOverdue(DateTime date) =>
      date.isBefore(DateTime.now()) && date.day != DateTime.now().day;

  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}
