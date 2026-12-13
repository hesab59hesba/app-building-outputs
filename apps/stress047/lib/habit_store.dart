import 'package:flutter/foundation.dart';

/// Returns a stable `yyyy-MM-dd` key for [date].
String dateKey(DateTime date) {
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${date.year}-$m-$d';
}

/// A single habit plus the set of days (as [dateKey] strings) it was done.
class Habit {
  final String id;
  final String name;
  final Set<String> completedDates;

  Habit({required this.id, required this.name, Set<String>? completedDates})
      : completedDates = completedDates ?? <String>{};

  bool isDoneOn(String key) => completedDates.contains(key);

  bool get isDoneToday => isDoneOn(dateKey(DateTime.now()));

  void toggleOn(String key) {
    if (!completedDates.remove(key)) {
      completedDates.add(key);
    }
  }

  /// Consecutive completed days ending today (or yesterday if today is
  /// still unchecked, so an unfinished day does not hide yesterday's run).
  int get streak {
    var day = DateTime.now();
    if (!isDoneOn(dateKey(day))) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var count = 0;
    while (isDoneOn(dateKey(day))) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }
}

/// In-memory state for the whole habit list.
class HabitStore extends ChangeNotifier {
  final List<Habit> _habits;

  HabitStore({List<Habit>? seed}) : _habits = seed ?? _defaultHabits();

  static List<Habit> _defaultHabits() {
    final yesterday = dateKey(DateTime.now().subtract(const Duration(days: 1)));
    return [
      Habit(
        id: 'h1',
        name: 'Drink 8 glasses of water',
        completedDates: {yesterday},
      ),
      Habit(id: 'h2', name: 'Read for 20 minutes'),
      Habit(
        id: 'h3',
        name: 'Move for 30 minutes',
        completedDates: {yesterday},
      ),
    ];
  }

  List<Habit> get habits => List.unmodifiable(_habits);

  int get total => _habits.length;

  int get doneToday => _habits.where((h) => h.isDoneToday).length;

  double get progress => total == 0 ? 0 : doneToday / total;

  bool get allDoneToday => total > 0 && doneToday == total;

  Habit? _find(String id) {
    for (final h in _habits) {
      if (h.id == id) return h;
    }
    return null;
  }

  void toggleToday(String id) {
    _find(id)?.toggleOn(dateKey(DateTime.now()));
    notifyListeners();
  }

  void addHabit(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(Habit(id: 'h${DateTime.now().microsecondsSinceEpoch}', name: trimmed));
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }
}
