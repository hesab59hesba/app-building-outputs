import 'package:flutter/foundation.dart';

/// Returns a stable `yyyy-mm-dd` key for a calendar day.
String dateKey(DateTime date) {
  final local = DateTime(date.year, date.month, date.day);
  return '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    this.completedDays = const <String>{},
  });

  final String id;
  final String name;
  final String emoji;
  final int colorValue;
  final Set<String> completedDays;

  bool isDoneOn(DateTime day) => completedDays.contains(dateKey(day));

  bool get isDoneToday => isDoneOn(DateTime.now());

  /// Counts consecutive completed days ending today (or yesterday if today is
  /// still unchecked, so a streak is not lost before the day is over).
  int get currentStreak {
    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!isDoneOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Habit copyWith({
    String? name,
    String? emoji,
    int? colorValue,
    Set<String>? completedDays,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colorValue: colorValue ?? this.colorValue,
      completedDays: completedDays ?? this.completedDays,
    );
  }
}
