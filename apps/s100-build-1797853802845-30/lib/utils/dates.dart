DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

int daysBetween(DateTime from, DateTime to) {
  final start = dateOnly(from);
  final end = dateOnly(to);
  return DateTime.utc(end.year, end.month, end.day)
      .difference(DateTime.utc(start.year, start.month, start.day))
      .inDays;
}

String dateKey(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year}-$month-$day';
}

const List<String> _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _months = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _shortWeekdays = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

String formatLongDate(DateTime value) =>
    '${_weekdays[value.weekday - 1]}, ${_months[value.month - 1]} ${value.day}';

String formatShortDate(DateTime value) =>
    '${_shortWeekdays[value.weekday - 1]}, ${_months[value.month - 1]} ${value.day}';

String formatMonthDay(DateTime value) =>
    '${_months[value.month - 1]} ${value.day}';

String shortWeekday(DateTime value) => _shortWeekdays[value.weekday - 1];

String narrowWeekday(DateTime value) =>
    _shortWeekdays[value.weekday - 1].substring(0, 1);

String greetingFor(DateTime value) {
  final hour = value.hour;
  if (hour < 12) {
    return 'Good morning';
  }
  if (hour < 18) {
    return 'Good afternoon';
  }
  return 'Good evening';
}
