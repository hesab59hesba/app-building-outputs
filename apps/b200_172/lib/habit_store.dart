import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final int id;
  String name;
  IconData icon;
  final Set<String> completedDates;

  static String dateKey(DateTime date) {
    final local = DateTime(date.year, date.month, date.day);
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

  bool get completedToday => isCompletedOn(DateTime.now());

  int get streak {
    var cursor = DateTime.now();
    if (!isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (isCompletedOn(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }
}

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) : _habits = habits ?? <Habit>[];

  final List<Habit> _habits;
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get total => _habits.length;

  int get completedCount => _habits.where((h) => h.completedToday).length;

  bool get allDone => total > 0 && completedCount == total;

  double get progress => total == 0 ? 0 : completedCount / total;

  Habit? habitById(int id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  void toggle(int id) {
    final habit = habitById(id);
    if (habit == null) return;
    final key = Habit.dateKey(DateTime.now());
    if (!habit.completedDates.remove(key)) {
      habit.completedDates.add(key);
    }
    notifyListeners();
  }

  Habit addHabit(String name, IconData icon) {
    final habit = Habit(id: _nextId++, name: name.trim(), icon: icon);
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void removeHabit(int id) {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  void updateHabit(int id, {String? name, IconData? icon}) {
    final habit = habitById(id);
    if (habit == null) return;
    if (name != null && name.trim().isNotEmpty) {
      habit.name = name.trim();
    }
    if (icon != null) {
      habit.icon = icon;
    }
    notifyListeners();
  }

  void restoreHabit(Habit habit, int index) {
    _habits.insert(index.clamp(0, _habits.length).toInt(), habit);
    notifyListeners();
  }

  factory HabitStore.seeded() {
    final now = DateTime.now();
    final store = HabitStore();
    final seedIcons = <IconData>[
      Icons.local_drink_outlined,
      Icons.directions_run,
      Icons.menu_book_outlined,
      Icons.self_improvement,
      Icons.bedtime_outlined,
    ];
    final seedNames = <String>[
      'Drink 8 glasses of water',
      'Move for 30 minutes',
      'Read 10 pages',
      'Meditate for 5 minutes',
      'Sleep before 11 pm',
    ];
    final streaks = <int>[5, 3, 7, 0, 2];
    for (var i = 0; i < seedNames.length; i++) {
      final habit = store.addHabit(seedNames[i], seedIcons[i]);
      for (var d = 1; d <= streaks[i]; d++) {
        habit.completedDates.add(
          Habit.dateKey(now.subtract(Duration(days: d))),
        );
      }
    }
    return store;
  }
}
