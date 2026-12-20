import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits, this.hapticsEnabled = true})
      : _habits = habits ?? <Habit>[];

  factory HabitStore.seeded() {
    final now = DateTime.now();
    final today = dateOnly(now);
    final habits = <Habit>[];

    const seeds = [
      (name: 'Drink water', emoji: '💧', color: Color(0xFF0E8C7F)),
      (name: 'Read 10 pages', emoji: '📖', color: Color(0xFF4C5FD5)),
      (name: 'Move for 20 min', emoji: '🏃', color: Color(0xFF2E7D5B)),
    ];

    for (var i = 0; i < seeds.length; i++) {
      final seed = seeds[i];
      final completed = <String>{};
      for (var offset = 1; offset <= 6; offset++) {
        if ((offset + i) % 3 != 0) {
          completed.add(dayKey(today.subtract(Duration(days: offset))));
        }
      }
      if (i == 0) {
        completed.add(dayKey(today));
      }
      habits.add(
        Habit(
          id: 'seed-$i',
          name: seed.name,
          emoji: seed.emoji,
          color: seed.color,
          createdAt: now.subtract(Duration(days: 7 - i)),
          completedDays: completed,
        ),
      );
    }

    return HabitStore(habits: habits);
  }

  final List<Habit> _habits;
  bool hapticsEnabled;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get total => _habits.length;

  int get completedToday => _habits.where((habit) => habit.isDoneToday).length;

  double get todayProgress => total == 0 ? 0 : completedToday / total;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak;
      if (streak > best) best = streak;
    }
    return best;
  }

  double completionFor(DateTime date) {
    if (total == 0) return 0;
    final done = _habits.where((habit) => habit.isDoneOn(date)).length;
    return done / total;
  }

  List<double> weeklyCompletion([DateTime? reference]) {
    final today = dateOnly(reference ?? DateTime.now());
    return List.generate(
      7,
      (index) => completionFor(today.subtract(Duration(days: 6 - index))),
    );
  }

  void toggleToday(String id) {
    final habit = _habitById(id);
    if (habit == null) return;
    habit.toggle(DateTime.now());
    notifyListeners();
  }

  void addHabit(HabitDraft draft) {
    final trimmed = draft.name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: draft.emoji,
        color: draft.color,
      ),
    );
    notifyListeners();
  }

  ({Habit habit, int index})? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) return null;
    final removed = _habits.removeAt(index);
    notifyListeners();
    return (habit: removed, index: index);
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void resetToday() {
    final key = dayKey(DateTime.now());
    var changed = false;
    for (final habit in _habits) {
      if (habit.completedDays.remove(key)) changed = true;
    }
    if (changed) notifyListeners();
  }

  void setHaptics(bool enabled) {
    if (hapticsEnabled == enabled) return;
    hapticsEnabled = enabled;
    notifyListeners();
  }

  Habit? _habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }
}
