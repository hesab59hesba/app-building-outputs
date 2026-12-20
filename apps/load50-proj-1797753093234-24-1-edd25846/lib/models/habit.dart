import 'package:flutter/material.dart';

import '../utils/dates.dart';

enum HabitCategory {
  hydration('Hydrate', Icons.water_drop_outlined),
  movement('Move', Icons.directions_walk_rounded),
  mindfulness('Calm', Icons.self_improvement_rounded),
  reading('Read', Icons.menu_book_rounded),
  focus('Focus', Icons.center_focus_strong_rounded),
  sleep('Sleep', Icons.bedtime_outlined);

  const HabitCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

@immutable
class Habit {
  Habit({
    required this.id,
    required this.title,
    this.note = '',
    required this.category,
    required Set<int> weekdays,
  }) : weekdays = Set<int>.unmodifiable(weekdays) {
    assert(weekdays.isNotEmpty, 'A habit needs at least one scheduled day.');
    assert(
      weekdays.every((day) => day >= DateTime.monday && day <= DateTime.sunday),
      'Weekdays must use DateTime weekday values.',
    );
  }

  final String id;
  final String title;
  final String note;
  final HabitCategory category;
  final Set<int> weekdays;

  bool isScheduledOn(DateTime day) => weekdays.contains(day.weekday);

  String get repeatLabel {
    final sorted = weekdays.toList()..sort();
    if (sorted.length == 7) {
      return 'Every day';
    }
    if (sorted.length == 5 &&
        sorted.first == DateTime.monday &&
        sorted.last == DateTime.friday) {
      return 'Weekdays';
    }
    if (sorted.length == 2 &&
        sorted.first == DateTime.saturday &&
        sorted.last == DateTime.sunday) {
      return 'Weekends';
    }
    return sorted.map(weekdayShortName).join(', ');
  }

  Habit copyWith({
    String? title,
    String? note,
    HabitCategory? category,
    Set<int>? weekdays,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      note: note ?? this.note,
      category: category ?? this.category,
      weekdays: weekdays ?? this.weekdays,
    );
  }
}
