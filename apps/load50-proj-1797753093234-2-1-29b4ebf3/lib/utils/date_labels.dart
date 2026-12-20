const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _monthNames = <String>[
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

String weekdayName(DateTime date) => _weekdayNames[date.weekday - 1];

String shortWeekday(DateTime date) => weekdayName(date).substring(0, 3);

String monthName(DateTime date) => _monthNames[date.month - 1];

String longDate(DateTime date) {
  return '${weekdayName(date)}, ${monthName(date)} ${date.day}';
}

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String streakLabel(int days) {
  return days == 1 ? '1 day streak' : '$days day streak';
}
