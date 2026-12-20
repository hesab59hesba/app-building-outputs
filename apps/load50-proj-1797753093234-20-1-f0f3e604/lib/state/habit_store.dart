import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) : _habits = habits ?? <Habit>[];

  factory HabitStore.seeded() {
    final today = DateTime.now();
    String key(int daysAgo) =>
        Habit.dateKey(DateTime(today.year, today.month, today.day - daysAgo));

    return HabitStore(
      habits: [
        Habit(
          id: 'water',
          title: 'Drink 8 glasses of water',
          icon: Icons.water_drop_outlined,
          color: const Color(0xFF2D7FF9),
          createdAt: today,
          completedDates: {key(0), key(1), key(2)},
        ),
        Habit(
          id: 'read',
          title: 'Read for 10 minutes',
          icon: Icons.menu_book_outlined,
          color: const Color(0xFF7C5CFF),
          createdAt: today,
          completedDates: {key(1), key(2), key(3), key(4)},
        ),
        Habit(
          id: 'walk',
          title: 'Take a 20 minute walk',
          icon: Icons.directions_walk,
          color: const Color(0xFF2E9E6B),
          createdAt: today,
          completedDates: {key(0)},
        ),
        Habit(
          id: 'breathe',
          title: 'Breathe and stretch',
          icon: Icons.self_improvement,
          color: const Color(0xFFE08A2E),
          createdAt: today,
          completedDates: {key(0), key(2)},
        ),
      ],
    );
  }

  final List<Habit> _habits;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get total => _habits.length;

  int get doneToday => _habits.where((habit) => habit.isDoneToday).length;

  double get todayProgress => total == 0 ? 0 : doneToday / total;

  bool get isComplete => total > 0 && doneToday == total;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      if (habit.currentStreak > best) {
        best = habit.currentStreak;
      }
    }
    return best;
  }

  int completedOn(DateTime date) =>
      _habits.where((habit) => habit.isDoneOn(date)).length;

  double get weeklyProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    var done = 0;
    for (final habit in _habits) {
      done += habit.doneInLastSevenDays();
    }
    return done / (_habits.length * 7);
  }

  void toggleToday(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        final key = Habit.dateKey(DateTime.now());
        if (!habit.completedDates.remove(key)) {
          habit.completedDates.add(key);
        }
        notifyListeners();
        return;
      }
    }
  }

  void addHabit({
    required String title,
    required IconData icon,
    required Color color,
  }) {
    final now = DateTime.now();
    _habits.add(
      Habit(
        id: '${now.microsecondsSinceEpoch}-${_habits.length}',
        title: title.trim(),
        icon: icon,
        color: color,
        createdAt: now,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }
}
