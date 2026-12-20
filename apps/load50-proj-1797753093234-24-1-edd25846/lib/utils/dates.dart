const List<String> weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> monthNames = <String>[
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

DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String dayKey(DateTime value) {
  final year = value.year.toString().padLeft(4, '0');
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String weekdayName(DateTime value) => weekdayNames[value.weekday - 1];

String weekdayShortName(int weekday) => weekdayNames[weekday - 1].substring(0, 3);

String weekdayInitial(DateTime value) => weekdayNames[value.weekday - 1][0];

String monthName(DateTime value) => monthNames[value.month - 1];

String formatFullDate(DateTime value) =>
    '${weekdayName(value)}, ${monthName(value)} ${value.day}';

String formatShortDate(DateTime value) =>
    '${weekdayShortName(value.weekday)}, ${monthName(value)} ${value.day}';
