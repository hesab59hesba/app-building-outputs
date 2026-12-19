class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;
  final Set<String> completedDates;

  static String dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

  int get currentStreak {
    var day = _dateOnly(DateTime.now());
    if (!isCompletedOn(day)) {
      day = _previousDay(day);
    }
    var streak = 0;
    while (isCompletedOn(day)) {
      streak++;
      day = _previousDay(day);
    }
    return streak;
  }

  int get longestStreak {
    if (completedDates.isEmpty) {
      return 0;
    }
    final days = completedDates.map(_parseKey).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final gap = days[i].difference(days[i - 1]).inDays;
      if (gap == 1) {
        run++;
        if (run > best) {
          best = run;
        }
      } else if (gap > 1) {
        run = 1;
      }
    }
    return best;
  }
}

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime _previousDay(DateTime value) =>
    DateTime(value.year, value.month, value.day - 1);

DateTime _parseKey(String key) {
  final parts = key.split('-');
  return DateTime.utc(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}
