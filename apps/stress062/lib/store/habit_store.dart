import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  final List<Habit> _habits = [
    Habit(id: 'water', name: 'Drink 8 glasses of water', emoji: '💧'),
    Habit(id: 'move', name: 'Move for 30 minutes', emoji: '🏃'),
    Habit(id: 'read', name: 'Read 10 pages', emoji: '📚'),
    Habit(id: 'sleep', name: 'Lights out by 11pm', emoji: '🛏️'),
  ];

  HabitStore() {
    final now = DateTime.now();
    for (var i = 1; i <= 3; i++) {
      _habits[0] = _habits[0].toggleOn(now.subtract(Duration(days: i)));
    }
    _habits[1] = _habits[1].toggleOn(now.subtract(const Duration(days: 1)));
  }

  List<Habit> get habits => List.unmodifiable(_habits);

  int get total => _habits.length;

  int get completedToday {
    final today = DateTime.now();
    return _habits.where((habit) => habit.isDoneOn(today)).length;
  }

  void toggleToday(String id) {
    final today = DateTime.now();
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;
    _habits[index] = _habits[index].toggleOn(today);
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(Habit.create(trimmed, emoji));
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void restore(Habit habit) {
    _habits.add(habit);
    notifyListeners();
  }
}
