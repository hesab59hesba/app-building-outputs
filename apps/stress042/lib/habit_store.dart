import 'package:flutter/foundation.dart';

String keyForDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Set<String> completedDays;

  bool isDoneOn(DateTime date) => completedDays.contains(keyForDate(date));

  int streakEndingToday() {
    var day = DateTime.now();
    day = DateTime(day.year, day.month, day.day);
    if (!isDoneOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDoneOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}

class HabitStore extends ChangeNotifier {
  final List<Habit> _habits;

  HabitStore({List<Habit> habits = const []}) : _habits = List.of(habits);

  factory HabitStore.withDefaults() {
    return HabitStore(habits: [
      Habit(id: 'water', name: 'Drink 8 glasses of water', emoji: '💧'),
      Habit(id: 'walk', name: 'Walk 20 minutes', emoji: '🚶'),
      Habit(id: 'read', name: 'Read 10 pages', emoji: '📖'),
    ]);
  }

  List<Habit> get habits => List.unmodifiable(_habits);

  int get doneTodayCount => _habits.where((h) => h.isDoneOn(DateTime.now())).length;

  void addHabit(String name, String emoji) {
    _habits.add(Habit(
      id: 'h${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      emoji: emoji,
    ));
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  void restoreHabit(Habit habit, int index) {
    _habits.insert(index, habit);
    notifyListeners();
  }

  void toggleToday(String id) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;
    final habit = _habits[index];
    final key = keyForDate(DateTime.now());
    final updated = Set<String>.of(habit.completedDays);
    if (!updated.remove(key)) {
      updated.add(key);
    }
    _habits[index] = Habit(
      id: habit.id,
      name: habit.name,
      emoji: habit.emoji,
      completedDays: updated,
    );
    notifyListeners();
  }
}
