import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/dates.dart';

class HabitIcons {
  const HabitIcons._();

  static const List<IconData> options = <IconData>[
    Icons.self_improvement,
    Icons.air,
    Icons.directions_walk,
    Icons.water_drop_outlined,
    Icons.menu_book_outlined,
    Icons.bedtime_outlined,
    Icons.fitness_center,
    Icons.music_note,
  ];

  static const List<String> labels = <String>[
    'Calm',
    'Breath',
    'Walk',
    'Water',
    'Read',
    'Sleep',
    'Move',
    'Music',
  ];

  static IconData at(int index) => options[index % options.length];
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.iconIndex,
    required this.createdAt,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final int iconIndex;
  final DateTime createdAt;
  final Set<String> completedDates;

  IconData get icon => HabitIcons.at(iconIndex);

  bool isDone(DateTime date) => completedDates.contains(dateKey(date));

  void toggle(DateTime date) {
    final key = dateKey(date);
    if (!completedDates.add(key)) {
      completedDates.remove(key);
    }
  }

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    var count = 0;
    while (isDone(cursor)) {
      count += 1;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  int longestStreak() {
    if (completedDates.isEmpty) {
      return 0;
    }
    final dates = completedDates.map(DateTime.parse).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < dates.length; i += 1) {
      if (daysBetween(dates[i - 1], dates[i]) == 1) {
        run += 1;
        best = math.max(best, run);
      } else {
        run = 1;
      }
    }
    return best;
  }

  int completionsInLast(int days, DateTime today) {
    var count = 0;
    for (var i = 0; i < days; i += 1) {
      if (isDone(addDays(today, -i))) {
        count += 1;
      }
    }
    return count;
  }
}
