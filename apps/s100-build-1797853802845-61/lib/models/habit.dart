import 'package:flutter/material.dart';

import '../utils/date_utils.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  String name;
  String emoji;
  int colorValue;
  final Set<String> completedDates;

  Color get color => Color(colorValue);

  bool isDone(DateTime day) => completedDates.contains(dayKey(day));

  void toggle(DateTime day) {
    final key = dayKey(day);
    if (!completedDates.remove(key)) {
      completedDates.add(key);
    }
  }

  int get currentStreak {
    var day = dateOnly(DateTime.now());
    if (!isDone(day)) {
      day = addDays(day, -1);
    }
    var streak = 0;
    while (isDone(day)) {
      streak++;
      day = addDays(day, -1);
    }
    return streak;
  }

  int doneInLast(int days, {DateTime? end}) {
    final base = dateOnly(end ?? DateTime.now());
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDone(addDays(base, -i))) {
        count++;
      }
    }
    return count;
  }
}
