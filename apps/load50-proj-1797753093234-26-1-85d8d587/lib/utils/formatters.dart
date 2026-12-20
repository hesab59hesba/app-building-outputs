const List<String> _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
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

const List<String> weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

String formatFullDate(DateTime date) =>
    '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';

String formatCompactDate(DateTime date) {
  final month = _months[date.month - 1].substring(0, 3);
  return '${_weekdays[date.weekday - 1]}, $month ${date.day}';
}

String greetingForHour(int hour) {
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

String streakLabel(int days, {bool short = false}) {
  if (short) return '$days ${days == 1 ? 'day' : 'days'}';
  return '$days day${days == 1 ? '' : 's'} streak';
}

String checkInLabel(int count) => '$count check-in${count == 1 ? '' : 's'}';
