import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;
  bool _hapticsEnabled = true;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get hapticsEnabled => _hapticsEnabled;
  bool get isEmpty => _habits.isEmpty;

  int doneCount(DateTime day) =>
      _habits.where((habit) => habit.isDone(day)).length;

  double completionFor(DateTime day) {
    if (_habits.isEmpty) return 0;
    return doneCount(day) / _habits.length;
  }

  void toggleHabit(int id, DateTime day) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) return;
    _habits[index].toggle(day);
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(Habit(id: _nextId++, name: trimmed, emoji: emoji));
    notifyListeners();
  }

  Habit? removeHabit(int id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) return null;
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, {int? index}) {
    final target =
        (index == null || index > _habits.length) ? _habits.length : index;
    _habits.insert(target, habit);
    notifyListeners();
  }

  void resetDay(DateTime day) {
    final key = dayKey(day);
    var changed = false;
    for (final habit in _habits) {
      changed = habit.completedDays.remove(key) || changed;
    }
    if (changed) notifyListeners();
  }

  void clearAll() {
    if (_habits.isEmpty) return;
    _habits.clear();
    notifyListeners();
  }

  void setHaptics(bool enabled) {
    if (_hapticsEnabled == enabled) return;
    _hapticsEnabled = enabled;
    notifyListeners();
  }

  void _seed() {
    final today = dateOnly(DateTime.now());
    Habit build(String name, String emoji, List<int> daysAgo) {
      return Habit(
        id: _nextId++,
        name: name,
        emoji: emoji,
        completedDays: daysAgo
            .map(
              (offset) => dayKey(
                DateTime(today.year, today.month, today.day - offset),
              ),
            )
            .toSet(),
      );
    }

    _habits.addAll(<Habit>[
      build('Drink water', '💧', <int>[1, 2, 3, 5, 6]),
      build('Read 10 pages', '📖', <int>[1, 3, 4, 5]),
      build('Walk 20 minutes', '🚶', <int>[2, 3, 5]),
      build('Evening stretch', '🧘', <int>[1, 2, 4, 6]),
    ]);
  }
}
