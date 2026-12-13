import 'package:flutter/foundation.dart';

String _dayKeyFor(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.completedDays,
  });

  final String id;
  final String name;
  final String emoji;
  final Set<String> completedDays;

  bool isDoneOn(String dayKey) => completedDays.contains(dayKey);

  Habit copyWith({String? emoji, Set<String>? completedDays}) {
    return Habit(
      id: id,
      name: name,
      emoji: emoji ?? this.emoji,
      completedDays: completedDays ?? this.completedDays,
    );
  }
}

class HabitStore extends ChangeNotifier {
  final List<Habit> _habits = [];
  int _nextId = 0;

  List<Habit> get habits => List.unmodifiable(_habits);

  String get todayKey => _dayKeyFor(DateTime.now());

  bool isDoneToday(Habit habit) => habit.isDoneOn(todayKey);

  int get doneTodayCount =>
      _habits.where((habit) => isDoneToday(habit)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneTodayCount / _habits.length;

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: trimmed,
        emoji: emoji,
        completedDays: <String>{},
      ),
    );
    notifyListeners();
  }

  void toggleToday(String habitId) {
    final key = todayKey;
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return;
    final habit = _habits[index];
    final days = Set<String>.from(habit.completedDays);
    if (!days.remove(key)) days.add(key);
    _habits[index] = habit.copyWith(completedDays: days);
    notifyListeners();
  }

  void removeHabit(String habitId) {
    _habits.removeWhere((habit) => habit.id == habitId);
    notifyListeners();
  }

  int streakFor(Habit habit) {
    var streak = 0;
    var day = DateTime.now();
    if (!habit.isDoneOn(_dayKeyFor(day))) {
      day = day.subtract(const Duration(days: 1));
    }
    while (habit.isDoneOn(_dayKeyFor(day))) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
