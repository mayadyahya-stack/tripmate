import 'package:intl/intl.dart';

/// أدوات تنسيق التاريخ
class AppDateUtils {
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayFormat = DateFormat('dd/MM/yyyy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');

  static String toDbString(DateTime date) => _dateFormat.format(date);

  static String toDisplayString(DateTime date) => _displayFormat.format(date);

  static String formatTime(String time) => time;

  static String getDayLabel(int dayNumber) => 'اليوم $dayNumber';
}
