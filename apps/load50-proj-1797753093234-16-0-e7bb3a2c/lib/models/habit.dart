DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

String dayKey(DateTime value) {
  final date = dateOnly(value);
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime startOfWeek(DateTime value) {
  final date = dateOnly(value);
  return date.subtract(Duration(days: date.weekday - 1));
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Set<String> completedDays;

  bool isDone(DateTime date) => completedDays.contains(dayKey(date));

  void toggle(DateTime date) {
    final key = dayKey(date);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDone(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDone(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int completionsInRange(DateTime start, DateTime end) {
    var count = 0;
    var cursor = dateOnly(start);
    final last = dateOnly(end);
    while (!cursor.isAfter(last)) {
      if (isDone(cursor)) {
        count += 1;
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    return count;
  }

  int get totalCompletions => completedDays.length;
}
