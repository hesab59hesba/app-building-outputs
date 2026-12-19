const List<String> weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> weekdayShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> weekdayInitials = <String>[
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S'
];

const List<String> weekdayTwoLetter = <String>[
  'Mo',
  'Tu',
  'We',
  'Th',
  'Fr',
  'Sa',
  'Su',
];

/// Human friendly summary of the weekdays a habit repeats on.
String scheduleLabel(Set<int> days) {
  if (days.isEmpty) {
    return 'No days selected';
  }
  if (days.length == 7) {
    return 'Every day';
  }
  const weekdays = <int>{1, 2, 3, 4, 5};
  const weekend = <int>{6, 7};
  if (days.length == weekdays.length && days.containsAll(weekdays)) {
    return 'Weekdays';
  }
  if (days.length == weekend.length && days.containsAll(weekend)) {
    return 'Weekends';
  }
  return <String>[
    for (var day = 1; day <= 7; day++)
      if (days.contains(day)) weekdayShort[day - 1],
  ].join(', ');
}

/// Short helper used beside the weekday picker inside the editor sheet.
String scheduleCountLabel(Set<int> days) {
  if (days.isEmpty) {
    return 'Choose at least one';
  }
  if (days.length == 7) {
    return 'Every day';
  }
  return '${days.length} ${days.length == 1 ? 'day' : 'days'} a week';
}

String greetingForHour(int hour) {
  if (hour < 12) {
    return 'Good morning';
  }
  if (hour < 17) {
    return 'Good afternoon';
  }
  return 'Good evening';
}

String streakCountLabel(int streak) =>
    '$streak ${streak == 1 ? 'day' : 'days'}';

String streakSentence(int streak) => streak == 0
    ? 'No active streak yet'
    : '${streakCountLabel(streak)} in a row';

String percentLabel(double rate) => '${(rate.clamp(0.0, 1.0) * 100).round()}%';
