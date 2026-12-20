DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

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

String weekdayShort(DateTime date) =>
    _weekdays[date.weekday - 1].substring(0, 3);

String weekdayLong(DateTime date) => _weekdays[date.weekday - 1];

String monthName(DateTime date) => _months[date.month - 1];

String longDate(DateTime date) =>
    '${weekdayLong(date)}, ${monthName(date)} ${date.day}';
