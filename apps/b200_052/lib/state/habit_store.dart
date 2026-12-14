import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seed();
    }
  }

  static const List<Color> _palette = <Color>[
    Colors.blue,
    Colors.deepPurple,
    Colors.orange,
    Colors.teal,
    Colors.pink,
    Colors.green,
    Colors.indigo,
    Colors.amber,
  ];

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int get completedToday =>
      _habits.where((habit) => habit.isCompletedToday).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int get bestStreak => _habits.isEmpty
      ? 0
      : _habits
          .map((habit) => habit.currentStreak)
          .reduce((a, b) => a > b ? a : b);

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  void toggleToday(String id) {
    habitById(id)?.toggle(DateTime.now());
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmed,
        emoji: emoji,
        color: _palette[_habits.length % _palette.length],
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void _seed() {
    final today = dateOnly(DateTime.now());
    DateTime back(int days) => today.subtract(Duration(days: days));

    _habits.addAll(<Habit>[
      Habit(
        id: 'water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        color: _palette[0],
        completedDates: <DateTime>{today, back(1), back(2)},
      ),
      Habit(
        id: 'read',
        name: 'Read for 20 minutes',
        emoji: '📚',
        color: _palette[1],
        completedDates: <DateTime>{back(1), back(2), back(3)},
      ),
      Habit(
        id: 'move',
        name: 'Move your body',
        emoji: '🏃',
        color: _palette[2],
        completedDates: <DateTime>{back(1), back(3)},
      ),
      Habit(
        id: 'meditate',
        name: 'Meditate for 5 minutes',
        emoji: '🧘',
        color: _palette[3],
      ),
    ]);
  }
}
