int dayKey(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime dateFromDayKey(int key) =>
    DateTime(key ~/ 10000, (key ~/ 100) % 100, key % 100);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<int>? completedDays,
  }) : completedDays = completedDays ?? <int>{};

  final int id;
  final String name;
  final String emoji;
  final Set<int> completedDays;

  bool isDone(DateTime day) => completedDays.contains(dayKey(day));

  void toggle(DateTime day) {
    final key = dayKey(day);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDone(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var streak = 0;
    while (isDone(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  int bestStreak() {
    if (completedDays.isEmpty) return 0;
    final keys = completedDays.toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < keys.length; i++) {
      final previous = dateFromDayKey(keys[i - 1]);
      final expected = dayKey(
        DateTime(previous.year, previous.month, previous.day + 1),
      );
      if (keys[i] == expected) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) best = run;
    }
    return best;
  }
}
