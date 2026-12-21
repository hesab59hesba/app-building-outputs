const List<String> _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdaysShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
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

String weekdayName(DateTime day) => _weekdays[day.weekday - 1];

String weekdayShort(DateTime day) => _weekdaysShort[day.weekday - 1];

String friendlyDate(DateTime day) => '${weekdayName(day)}, ${_months[day.month - 1]} ${day.day}';

String shortDate(DateTime day) => '${_months[day.month - 1].substring(0, 3)} ${day.day}';
