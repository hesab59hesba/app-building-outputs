import 'package:flutter/material.dart';

const List<String> kWeekdayShort = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> kWeekdaySingle = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const List<String> kWeekdayLong = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> kMonthShort = [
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

const List<String> kMonthLong = [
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

/// Strips the time of day so dates can be compared safely.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Stable key for a calendar day, used to store check-ins.
String dayKey(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year}-$month-$day';
}

String formatLongDate(DateTime value) =>
    '${kWeekdayLong[value.weekday - 1]}, ${value.day} '
    '${kMonthLong[value.month - 1]}';

String formatDayRange(DateTime start, DateTime end) {
  if (start.month == end.month && start.year == end.year) {
    return '${start.day} to ${end.day} ${kMonthShort[end.month - 1]}';
  }
  return '${kMonthShort[start.month - 1]} ${start.day} to '
      '${kMonthShort[end.month - 1]} ${end.day}';
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    required Set<int> days,
    required this.createdOn,
    Set<String>? doneKeys,
  })  : days = Set<int>.from(days),
        doneKeys = doneKeys ?? <String>{};

  final String id;
  String name;
  String emoji;

  /// ARGB value of the habit's accent color.
  int colorValue;

  /// Weekdays the habit repeats on, using [DateTime.weekday] values (1 to 7).
  Set<int> days;
  final DateTime createdOn;

  /// Keys ([dayKey]) of every day this habit was checked off.
  final Set<String> doneKeys;

  Color get color => Color(colorValue);

  bool isScheduledOn(DateTime day) => days.contains(day.weekday);

  bool isDoneOn(DateTime day) => doneKeys.contains(dayKey(day));

  String get repeatLabel {
    if (days.length == 7) return 'Every day';
    if (days.length == 5 && !days.contains(DateTime.saturday) &&
        !days.contains(DateTime.sunday)) {
      return 'Weekdays';
    }
    if (days.length == 2 && days.contains(DateTime.saturday) &&
        days.contains(DateTime.sunday)) {
      return 'Weekends';
    }
    final sorted = days.toList()..sort();
    return sorted.map((d) => kWeekdayShort[d - 1]).join(', ');
  }
}

/// Completion numbers for one calendar day.
class DayProgress {
  const DayProgress({
    required this.day,
    required this.done,
    required this.scheduled,
  });

  final DateTime day;
  final int done;
  final int scheduled;

  double get ratio => scheduled == 0 ? 0 : done / scheduled;
  bool get isComplete => scheduled > 0 && done == scheduled;
}
