class AppDates {
  const AppDates._();

  static const List<String> _weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _weekdaysShort = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _months = <String>[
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

  static DateTime dayOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static String key(DateTime value) {
    final String month = value.month.toString().padLeft(2, '0');
    final String day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }

  static String longDate(DateTime value) {
    return '${_weekdays[value.weekday - 1]}, '
        '${_months[value.month - 1]} ${value.day}';
  }

  static String shortWeekday(DateTime value) {
    return _weekdaysShort[value.weekday - 1];
  }

  static String dayLabel(DateTime value) {
    final DateTime today = dayOnly(DateTime.now());
    final DateTime day = dayOnly(value);
    final int difference = today.difference(day).inDays;
    if (difference == 0) {
      return 'Today';
    }
    if (difference == 1) {
      return 'Yesterday';
    }
    return shortWeekday(day);
  }

  static String percent(double ratio) {
    return '${(ratio * 100).round()}%';
  }
}
