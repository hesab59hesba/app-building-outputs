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

String formatFullDate(DateTime date) =>
    '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';

String formatWeekday(DateTime date) => _weekdays[date.weekday - 1];

String formatWeekdayShort(DateTime date) =>
    _weekdays[date.weekday - 1].substring(0, 3);

String formatMonthDay(DateTime date) =>
    '${_months[date.month - 1].substring(0, 3)} ${date.day}';
