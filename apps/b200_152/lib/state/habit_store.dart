import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  final List<Habit> _habits = <Habit>[
    Habit(id: 'seed-1', name: 'Drink 8 glasses of water', emoji: '💧'),
    Habit(id: 'seed-2', name: 'Read 20 pages', emoji: '📚'),
    Habit(id: 'seed-3', name: 'Exercise for 30 minutes', emoji: '🏃'),
  ];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get total => _habits.length;

  int get completedToday =>
      _habits.where((Habit habit) => habit.isCompletedToday).length;

  double get todayProgress =>
      total == 0 ? 0 : completedToday / total;

  void toggleToday(Habit habit) {
    final key = Habit.keyFor(DateTime.now());
    if (!habit.completedDays.remove(key)) {
      habit.completedDays.add(key);
    }
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((Habit habit) => habit.id == id);
    notifyListeners();
  }
}
