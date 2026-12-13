import 'package:flutter/foundation.dart';

String dateKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

DateTime normalize(DateTime day) => DateTime(day.year, day.month, day.day);

DateTime shiftDay(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Set<String> completedDates;

  bool isDone(DateTime day) => completedDates.contains(dateKey(day));

  int get streak {
    var cursor = normalize(DateTime.now());
    if (!isDone(cursor)) cursor = shiftDay(cursor, -1);
    var count = 0;
    while (isDone(cursor)) {
      count++;
      cursor = shiftDay(cursor, -1);
    }
    return count;
  }

  void toggle(DateTime day) {
    final key = dateKey(day);
    if (!completedDates.remove(key)) completedDates.add(key);
  }

  Habit copy() => Habit(
        id: id,
        name: name,
        emoji: emoji,
        completedDates: {...completedDates},
      );
}

class HabitStore extends ChangeNotifier {
  final List<Habit> _habits = [];
  DateTime _selectedDay = normalize(DateTime.now());

  HabitStore() {
    final today = dateKey(DateTime.now());
    final yesterday = dateKey(shiftDay(DateTime.now(), -1));
    _habits.addAll([
      Habit(
        id: 'h1',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        completedDates: {yesterday, today},
      ),
      Habit(
        id: 'h2',
        name: 'Stretch for 10 minutes',
        emoji: '🧘',
        completedDates: {yesterday},
      ),
      Habit(id: 'h3', name: 'Read 20 pages', emoji: '📚'),
    ]);
  }

  List<Habit> get habits => List.unmodifiable(_habits);
  DateTime get selectedDay => _selectedDay;
  int get totalCount => _habits.length;
  bool get isToday => dateKey(_selectedDay) == dateKey(DateTime.now());

  int get doneCount => _habits.where((h) => h.isDone(_selectedDay)).length;

  int doneOn(DateTime day) => _habits.where((h) => h.isDone(day)).length;

  List<DateTime> get lastSevenDays =>
      [for (var i = 6; i >= 0; i--) shiftDay(DateTime.now(), -i)];

  void selectDay(DateTime day) {
    final target = normalize(day);
    if (target.isAfter(normalize(DateTime.now()))) return;
    if (target == _selectedDay) return;
    _selectedDay = target;
    notifyListeners();
  }

  void jumpToToday() {
    selectDay(DateTime.now());
  }

  void toggleHabit(String id, {DateTime? day}) {
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.toggle(day ?? _selectedDay);
        notifyListeners();
        return;
      }
    }
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(Habit(
      id: 'h${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      emoji: emoji,
    ));
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }
}
