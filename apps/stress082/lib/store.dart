import 'package:flutter/foundation.dart';

/// Normalizes a DateTime to midnight of the same local day so that
/// day-based comparisons and set lookups work reliably.
DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
  }) : _completions = <DateTime>{};

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;
  final Set<DateTime> _completions;

  bool isDoneOn(DateTime day) => _completions.contains(dayOf(day));

  void toggleDay(DateTime day) {
    final d = dayOf(day);
    if (!_completions.remove(d)) {
      _completions.add(d);
    }
  }

  /// Consecutive days completed, counting back from today. If today is not
  /// yet done, the streak counting starts from yesterday so an unfinished
  /// today does not reset a live streak.
  int get streak {
    final today = dayOf(DateTime.now());
    var cursor = _completions.contains(today)
        ? today
        : today.subtract(const Duration(days: 1));
    var count = 0;
    while (_completions.contains(cursor)) {
      count += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _habits.addAll([
      Habit(
        id: 'seed-water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        createdAt: dayOf(DateTime.now()),
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        emoji: '📖',
        createdAt: dayOf(DateTime.now()),
      ),
      Habit(
        id: 'seed-move',
        name: 'Move for 30 minutes',
        emoji: '🏃',
        createdAt: dayOf(DateTime.now()),
      ),
    ]);
  }

  final List<Habit> _habits = [];

  List<Habit> get habits => List.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int get doneToday =>
      _habits.where((h) => h.isDoneOn(DateTime.now())).length;

  bool get isTodayComplete =>
      totalHabits > 0 && doneToday == totalHabits;

  void toggleToday(Habit habit) {
    habit.toggleDay(DateTime.now());
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmed,
        emoji: emoji,
        createdAt: dayOf(DateTime.now()),
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }
}
