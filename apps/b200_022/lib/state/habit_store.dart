import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get total => _habits.length;

  int get completedToday =>
      _habits.where((Habit habit) => habit.isDoneToday).length;

  double get progress => _habits.isEmpty ? 0 : completedToday / _habits.length;

  bool get allDone => _habits.isNotEmpty && completedToday == _habits.length;

  String _newId() => 'habit-${_nextId++}';

  void _seed() {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));
    final threeDaysAgo = today.subtract(const Duration(days: 3));

    _habits.addAll(<Habit>[
      Habit(
        id: _newId(),
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        colorValue: 0xFF4FC3F7,
        completedDays: <String>{
          dateKey(today),
          dateKey(yesterday),
          dateKey(twoDaysAgo),
        },
      ),
      Habit(
        id: _newId(),
        name: 'Read for 20 minutes',
        emoji: '📚',
        colorValue: 0xFFFFB74D,
        completedDays: <String>{
          dateKey(yesterday),
          dateKey(twoDaysAgo),
          dateKey(threeDaysAgo),
        },
      ),
      Habit(
        id: _newId(),
        name: 'Work out',
        emoji: '🏋️',
        colorValue: 0xFFE57373,
        completedDays: <String>{dateKey(today), dateKey(twoDaysAgo)},
      ),
      Habit(
        id: _newId(),
        name: 'Meditate for 10 minutes',
        emoji: '🧘',
        colorValue: 0xFF9575CD,
      ),
      Habit(
        id: _newId(),
        name: 'Write in journal',
        emoji: '✍️',
        colorValue: 0xFF81C784,
        completedDays: <String>{dateKey(today)},
      ),
    ]);
  }

  void toggleToday(String id) {
    final index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    final habit = _habits[index];
    final key = dateKey(DateTime.now());
    final days = Set<String>.of(habit.completedDays);
    if (!days.add(key)) {
      days.remove(key);
    }
    _habits[index] = habit.copyWith(completedDays: days);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: _newId(),
        name: trimmed,
        emoji: emoji,
        colorValue: colorValue,
      ),
    );
    notifyListeners();
  }

  Habit? removeHabit(String id) {
    final index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, int index) {
    final target = index < 0
        ? 0
        : (index > _habits.length ? _habits.length : index);
    _habits.insert(target, habit);
    notifyListeners();
  }
}
