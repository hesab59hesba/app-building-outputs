import 'package:flutter/foundation.dart';

/// A single habit and the set of days (as `yyyy-MM-dd` keys) it was completed.
@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    this.completedDays = const <String>{},
  });

  final String id;
  final String name;
  final String emoji;
  final Set<String> completedDays;

  /// Returns a stable local-date key such as `2026-12-13`.
  static String dayKey(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  bool isCompletedOn(DateTime day) => completedDays.contains(dayKey(day));

  /// Consecutive completed days ending today (or yesterday when today is
  /// still unchecked, so an unfinished today does not break the streak).
  int currentStreak() {
    final today = DateTime.now();
    var cursor = DateTime(today.year, today.month, today.day);
    if (!completedDays.contains(dayKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (completedDays.contains(dayKey(cursor))) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Habit copyWith({
    String? id,
    String? name,
    String? emoji,
    Set<String>? completedDays,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      completedDays: completedDays ?? this.completedDays,
    );
  }
}
