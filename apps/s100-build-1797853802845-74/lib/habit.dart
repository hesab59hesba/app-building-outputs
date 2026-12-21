import 'package:flutter/material.dart';

DateTime dayOnly(DateTime value) => DateTime(value.year, value.month, value.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.colorValue,
    Set<DateTime>? completions,
  }) : completions = completions ?? <DateTime>{};

  final int id;
  String name;
  IconData icon;
  int colorValue;
  final Set<DateTime> completions;

  Color get color => Color(colorValue);

  bool isDone(DateTime day) => completions.contains(dayOnly(day));

  void toggle(DateTime day) {
    final key = dayOnly(day);
    if (!completions.remove(key)) {
      completions.add(key);
    }
  }

  int get totalDone => completions.length;

  int streakFor(DateTime today) {
    var cursor = dayOnly(today);
    if (!isDone(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDone(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int doneInRange(DateTime start, int days) {
    final from = dayOnly(start);
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDone(from.add(Duration(days: i)))) count++;
    }
    return count;
  }
}
