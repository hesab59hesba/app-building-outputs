import 'package:flutter/foundation.dart';

String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    DateTime? createdAt,
    Set<String>? completedDays,
  })  : createdAt = createdAt ?? DateTime.now(),
        completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  final DateTime createdAt;
  final Set<String> completedDays;

  bool isDone(DateTime day) => completedDays.contains(dayKey(day));

  void toggle(DateTime day) {
    final key = dayKey(day);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int currentStreak(DateTime from) {
    var cursor = dateOnly(from);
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

  double completionRate(int days, DateTime end) {
    if (days <= 0) return 0;
    var done = 0;
    final last = dateOnly(end);
    for (var i = 0; i < days; i += 1) {
      if (isDone(last.subtract(Duration(days: i)))) done += 1;
    }
    return done / days;
  }

  int completedInRange(int days, DateTime end) {
    var done = 0;
    final last = dateOnly(end);
    for (var i = 0; i < days; i += 1) {
      if (isDone(last.subtract(Duration(days: i)))) done += 1;
    }
    return done;
  }
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int doneCount(DateTime day) =>
      _habits.where((habit) => habit.isDone(day)).length;

  double progressFor(DateTime day) {
    if (_habits.isEmpty) return 0;
    return doneCount(day) / _habits.length;
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void editHabit(Habit habit, {required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    habit.name = trimmed;
    habit.emoji = emoji;
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void toggleHabit(Habit habit, DateTime day) {
    habit.toggle(day);
    notifyListeners();
  }

  void _seed() {
    final today = dateOnly(DateTime.now());
    const starters = <(String, String)>[
      ('Drink water', '💧'),
      ('Read 10 pages', '📖'),
      ('Move for 20 min', '🏃'),
      ('Meditate', '🧘'),
    ];
    for (var i = 0; i < starters.length; i += 1) {
      final habit = Habit(
        id: 'starter-$i',
        name: starters[i].$1,
        emoji: starters[i].$2,
        createdAt: today.subtract(const Duration(days: 45)),
      );
      for (var d = 0; d < 14; d += 1) {
        final day = today.subtract(Duration(days: d));
        if ((d + i) % (i + 2) != 0) {
          habit.completedDays.add(dayKey(day));
        }
      }
      _habits.add(habit);
    }
  }
}
