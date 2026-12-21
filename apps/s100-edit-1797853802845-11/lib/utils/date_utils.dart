const List<String> _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdayShort = [
  'Mo',
  'Tu',
  'We',
  'Th',
  'Fr',
  'Sa',
  'Su',
];

const List<String> _months = [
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

DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String weekdayLong(DateTime date) => _weekdays[date.weekday - 1];

String weekdayShort(DateTime date) => _weekdayShort[date.weekday - 1];

String monthName(DateTime date) => _months[date.month - 1];

String formatFullDate(DateTime date) =>
    '${weekdayLong(date)}, ${monthName(date)} ${date.day}';

List<DateTime> recentDays(int count, {DateTime? now}) {
  final today = dayOnly(now ?? DateTime.now());
  return List<DateTime>.generate(
    count,
    (index) => today.subtract(Duration(days: count - 1 - index)),
  );
}
