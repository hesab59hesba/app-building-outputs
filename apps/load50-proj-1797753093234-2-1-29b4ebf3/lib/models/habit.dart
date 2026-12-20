class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    required this.createdAt,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final int colorIndex;
  final DateTime createdAt;
  final Set<String> completedDays;

  static DateTime dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static String keyFor(DateTime value) {
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  bool isDoneOn(DateTime date) => completedDays.contains(keyFor(date));

  void toggleOn(DateTime date) {
    final key = keyFor(date);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int completionsInLastDays(DateTime today, int days) {
    if (days <= 0) {
      return 0;
    }
    final end = dateOnly(today);
    var count = 0;
    for (var offset = 0; offset < days; offset++) {
      final day = DateTime(end.year, end.month, end.day - offset);
      if (isDoneOn(day)) {
        count++;
      }
    }
    return count;
  }

  int _streakEndingOn(DateTime day) {
    var count = 0;
    var cursor = dateOnly(day);
    while (isDoneOn(cursor)) {
      count++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return count;
  }

  int currentStreak(DateTime today) {
    final end = dateOnly(today);
    if (isDoneOn(end)) {
      return _streakEndingOn(end);
    }
    final yesterday = DateTime(end.year, end.month, end.day - 1);
    return _streakEndingOn(yesterday);
  }

  int get totalCompletions => completedDays.length;
}
