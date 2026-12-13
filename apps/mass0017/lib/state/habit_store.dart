import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    final today = normalizeDay(DateTime.now());
    _habits.addAll([
      Habit(
        id: 'seed-1',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        createdAt: today,
        completions: {today},
      ),
      Habit(
        id: 'seed-2',
        name: 'Read 20 minutes',
        emoji: '📖',
        createdAt: today,
      ),
      Habit(
        id: 'seed-3',
        name: 'Move your body',
        emoji: '🏃',
        createdAt: today,
      ),
      Habit(
        id: 'seed-4',
        name: 'Tidy one small thing',
        emoji: '🧹',
        createdAt: today,
      ),
    ]);
  }

  final List<Habit> _habits = [];
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => normalizeDay(DateTime.now());

  int get doneToday =>
      _habits.where((habit) => habit.completions.contains(today)).length;

  int get total => _habits.length;

  double get progress => total == 0 ? 0 : doneToday / total;

  bool get allDone => total > 0 && doneToday == total;

  bool isDoneToday(Habit habit) => habit.completions.contains(today);

  int streakOf(Habit habit) {
    var day = today;
    if (!habit.completions.contains(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (habit.completions.contains(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(Habit(
      id: 'habit-${_nextId++}',
      name: trimmed,
      emoji: emoji,
      createdAt: today,
    ));
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void toggleToday(String id) {
    final habit = _find(id);
    if (habit == null) {
      return;
    }
    if (!habit.completions.remove(today)) {
      habit.completions.add(today);
    }
    notifyListeners();
  }

  Habit? _find(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }
}
