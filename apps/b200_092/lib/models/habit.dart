import 'package:flutter/foundation.dart';

/// A single habit whose completions are tracked by calendar day.
@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    this.completedDays = const <String>{},
  });

  final int id;
  final String name;
  final String emoji;

  /// Day keys (yyyy-mm-dd) on which this habit was completed.
  final Set<String> completedDays;

  Habit copyWith({String? name, String? emoji, Set<String>? completedDays}) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      completedDays: completedDays ?? this.completedDays,
    );
  }
}

/// Formats [date] as a stable yyyy-mm-dd key used for day bookkeeping.
String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
