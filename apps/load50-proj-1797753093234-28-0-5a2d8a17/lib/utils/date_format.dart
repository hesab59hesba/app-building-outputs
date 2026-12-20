const List<String> _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _monthNames = [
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

const List<String> _weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

String formatLongDate(DateTime date) {
  final weekday = _weekdayNames[date.weekday - 1];
  final month = _monthNames[date.month - 1];
  return '$weekday, ${date.day} $month';
}

String formatShortDate(DateTime date) {
  final month = _monthNames[date.month - 1].substring(0, 3);
  return '${date.day} $month';
}

String weekdayInitial(DateTime date) => _weekdayInitials[date.weekday - 1];
