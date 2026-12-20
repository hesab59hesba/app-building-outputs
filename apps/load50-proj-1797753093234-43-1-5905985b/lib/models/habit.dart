import 'dart:math' as math;

import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdOn,
    Set<DateTime>? completedDates,
  }) : completedDates = completedDates ?? <DateTime>{};

  final String id;
  final String name;
  final String emoji;
  final DateTime createdOn;
  final Set<DateTime> completedDates;

  bool isCompletedOn(DateTime date) => completedDates.contains(dateOnly(date));

  int streakOn(DateTime date) {
    var cursor = dateOnly(date);
    if (!completedDates.contains(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (completedDates.contains(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int get longestStreak {
    if (completedDates.isEmpty) {
      return 0;
    }
    final sorted = completedDates.toList()..sort();
    var best = 1;
    var current = 1;
    for (var i = 1; i < sorted.length; i++) {
      if (sorted[i] == addDays(sorted[i - 1], 1)) {
        current++;
      } else {
        current = 1;
      }
      best = math.max(best, current);
    }
    return best;
  }

  int completionsInLastSevenDays(DateTime today) {
    var count = 0;
    for (var offset = 0; offset < 7; offset++) {
      if (isCompletedOn(addDays(today, -offset))) {
        count++;
      }
    }
    return count;
  }
}
