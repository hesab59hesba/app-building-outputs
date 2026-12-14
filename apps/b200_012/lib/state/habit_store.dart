import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  DateTime _selectedDate = Habit.dateOnly(DateTime.now());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  DateTime get selectedDate => _selectedDate;
  bool get isEmpty => _habits.isEmpty;

  bool get isToday => _sameDay(_selectedDate, DateTime.now());

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _seed() {
    final today = Habit.dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));

    _habits.addAll(<Habit>[
      Habit(
        id: 'habit-water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        colorValue: 0xFF2196F3,
        completed: <String>{Habit.keyFor(today)},
      ),
      Habit(
        id: 'habit-read',
        name: 'Read for 20 minutes',
        emoji: '📚',
        colorValue: 0xFFFF9800,
        completed: <String>{
          Habit.keyFor(yesterday),
          Habit.keyFor(twoDaysAgo),
        },
      ),
      Habit(
        id: 'habit-move',
        name: 'Move your body',
        emoji: '🏃',
        colorValue: 0xFF4CAF50,
      ),
    ]);
  }

  int completedCount(DateTime date) =>
      _habits.where((habit) => habit.isCompletedOn(date)).length;

  double progressFor(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedCount(date) / _habits.length;
  }

  int get totalCompletions =>
      _habits.fold(0, (sum, habit) => sum + habit.totalCompletions);

  void toggleHabit(Habit habit) {
    habit.toggle(_selectedDate);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    _habits.insert(
      0,
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        emoji: emoji,
        colorValue: colorValue,
      ),
    );
    notifyListeners();
  }

  void restoreHabit(Habit habit) {
    if (_habits.any((existing) => existing.id == habit.id)) {
      return;
    }
    _habits.insert(0, habit);
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.removeWhere((existing) => existing.id == habit.id);
    notifyListeners();
  }

  void selectDate(DateTime date) {
    _selectedDate = Habit.dateOnly(date);
    notifyListeners();
  }

  void shiftDay(int delta) {
    selectDate(_selectedDate.add(Duration(days: delta)));
  }

  void selectToday() {
    selectDate(DateTime.now());
  }
}
