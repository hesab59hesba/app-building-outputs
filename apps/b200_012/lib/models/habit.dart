class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    Set<String>? completed,
  }) : completedDates = completed ?? <String>{};

  final String id;
  String name;
  String emoji;
  int colorValue;
  final Set<String> completedDates;

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String keyFor(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  bool isCompletedOn(DateTime date) => completedDates.contains(keyFor(date));

  void toggle(DateTime date) {
    final key = keyFor(date);
    if (!completedDates.remove(key)) {
      completedDates.add(key);
    }
  }

  int get totalCompletions => completedDates.length;

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
