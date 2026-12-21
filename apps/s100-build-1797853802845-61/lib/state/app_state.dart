import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/date_utils.dart';

class AppState extends ChangeNotifier {
  AppState({bool seed = true}) {
    if (seed) {
      _seed();
    }
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List.unmodifiable(_habits);

  int get completedToday =>
      _habits.where((habit) => habit.isDone(DateTime.now())).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  bool get allDoneToday =>
      _habits.isNotEmpty && completedToday == _habits.length;

  int get checkInsThisWeek =>
      _habits.fold(0, (sum, habit) => sum + habit.doneInLast(7));

  int get bestStreak => _habits.fold(
        0,
        (best, habit) =>
            habit.currentStreak > best ? habit.currentStreak : best,
      );

  void _seed() {
    final today = dateOnly(DateTime.now());
    String key(int daysAgo) => dayKey(addDays(today, -daysAgo));

    _habits.addAll([
      Habit(
        id: 'water',
        name: 'Drink water',
        emoji: '💧',
        colorValue: 0xFF3C7A8C,
        completedDates: {key(0), key(1), key(2), key(3), key(5)},
      ),
      Habit(
        id: 'read',
        name: 'Read 10 pages',
        emoji: '📖',
        colorValue: 0xFF7B6BA8,
        completedDates: {key(1), key(2), key(3), key(4), key(6)},
      ),
      Habit(
        id: 'walk',
        name: 'Evening walk',
        emoji: '🌿',
        colorValue: 0xFF5C8A5A,
        completedDates: {key(1), key(3), key(5)},
      ),
    ]);
  }

  void toggleToday(Habit habit) {
    habit.toggle(DateTime.now());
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
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmed,
        emoji: emoji,
        colorValue: colorValue,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    habit
      ..name = trimmed
      ..emoji = emoji
      ..colorValue = colorValue;
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  List<double> weeklyCompletion({int days = 7}) {
    if (_habits.isEmpty) {
      return List<double>.filled(days, 0);
    }
    final today = dateOnly(DateTime.now());
    return List<double>.generate(days, (index) {
      final day = addDays(today, -(days - 1 - index));
      final done = _habits.where((habit) => habit.isDone(day)).length;
      return done / _habits.length;
    });
  }

  List<DateTime> get lastSevenDays {
    final today = dateOnly(DateTime.now());
    return List<DateTime>.generate(7, (index) => addDays(today, -(6 - index)));
  }
}
