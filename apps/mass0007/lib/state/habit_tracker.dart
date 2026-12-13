import 'package:flutter/foundation.dart';

import '../models/habit.dart';

/// In-memory store for all habits and their daily completion history.
class HabitTracker extends ChangeNotifier {
  HabitTracker({List<Habit> habits = defaultHabits})
      : _habits = List.of(habits);

  static const List<Habit> defaultHabits = [
    Habit(id: 'h1', name: 'Drink 8 glasses of water', emoji: '💧'),
    Habit(id: 'h2', name: 'Move for 30 minutes', emoji: '🏃'),
    Habit(id: 'h3', name: 'Read 10 pages', emoji: '📚'),
  ];

  final List<Habit> _habits;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get todayTotal => _habits.length;

  int get todayCompleted =>
      _habits.where((h) => h.isCompletedOn(DateTime.now())).length;

  double get todayProgress =>
      todayTotal == 0 ? 0 : todayCompleted / todayTotal;

  void toggleToday(String habitId) {
    final key = Habit.dayKey(DateTime.now());
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index == -1) return;
    final days = Set.of(_habits[index].completedDays);
    if (!days.remove(key)) days.add(key);
    _habits[index] = _habits[index].copyWith(completedDays: days);
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'h${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String habitId) {
    _habits.removeWhere((h) => h.id == habitId);
    notifyListeners();
  }

  /// Re-inserts a habit at [index] (used by the delete "Undo" snackbar).
  void restoreHabit(Habit habit, int index) {
    final position = index < 0
        ? 0
        : index > _habits.length
            ? _habits.length
            : index;
    _habits.insert(position, habit);
    notifyListeners();
  }
}
