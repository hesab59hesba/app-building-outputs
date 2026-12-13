import 'package:flutter/foundation.dart';

@immutable
class Habit {
  final String id;
  final String name;
  final String emoji;
  final Set<String> completedDates;

  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  factory Habit.create(String name, String emoji) {
    return Habit(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      emoji: emoji,
    );
  }

  static String dateKey(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  bool isDoneOn(DateTime day) => completedDates.contains(dateKey(day));

  int get streak {
    var count = 0;
    var day = DateTime.now();
    if (!isDoneOn(day)) day = day.subtract(const Duration(days: 1));
    while (isDoneOn(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  Habit toggleOn(DateTime day) {
    final next = Set<String>.from(completedDates);
    final key = dateKey(day);
    if (!next.remove(key)) next.add(key);
    return copyWith(completedDates: next);
  }

  Habit copyWith({String? name, String? emoji, Set<String>? completedDates}) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      completedDates: completedDates ?? this.completedDates,
    );
  }
}
