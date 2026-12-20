DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String dayKey(DateTime day) {
  final y = day.year.toString().padLeft(4, '0');
  final m = day.month.toString().padLeft(2, '0');
  final d = day.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

const List<String> weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const List<String> weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> monthShortNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> monthLongNames = [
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

String weekdayShort(DateTime day) =>
    weekdayNames[day.weekday - 1].substring(0, 3);

String weekdayLong(DateTime day) => weekdayNames[day.weekday - 1];

String monthShort(DateTime day) => monthShortNames[day.month - 1];

String monthLong(DateTime day) => monthLongNames[day.month - 1];

/// A short, friendly label for the day switcher, relative to [today].
String relativeDayLabel(DateTime day, DateTime today) {
  final date = '${monthShort(day)} ${day.day}';
  if (isSameDay(day, today)) return 'Today, $date';
  if (isSameDay(day, addDays(today, -1))) return 'Yesterday, $date';
  return '${weekdayShort(day)}, $date';
}

/// An unambiguous spoken or written date, such as "Saturday, December 20".
String fullDateLabel(DateTime day) =>
    '${weekdayLong(day)}, ${monthLong(day)} ${day.day}';

String dayCountLabel(int count) => count == 1 ? '1 day' : '$count days';
