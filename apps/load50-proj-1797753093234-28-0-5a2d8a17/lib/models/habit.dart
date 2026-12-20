import 'package:flutter/material.dart';

enum DayPart { morning, afternoon, evening, anytime }

extension DayPartInfo on DayPart {
  String get label => switch (this) {
        DayPart.morning => 'Morning',
        DayPart.afternoon => 'Afternoon',
        DayPart.evening => 'Evening',
        DayPart.anytime => 'Anytime',
      };

  IconData get icon => switch (this) {
        DayPart.morning => Icons.wb_twilight_rounded,
        DayPart.afternoon => Icons.wb_sunny_outlined,
        DayPart.evening => Icons.bedtime_outlined,
        DayPart.anytime => Icons.schedule_rounded,
      };
}

class HabitIconChoice {
  final IconData icon;
  final String label;

  const HabitIconChoice(this.icon, this.label);
}

const List<HabitIconChoice> habitIconChoices = [
  HabitIconChoice(Icons.water_drop_rounded, 'Water'),
  HabitIconChoice(Icons.self_improvement_rounded, 'Mindfulness'),
  HabitIconChoice(Icons.menu_book_rounded, 'Reading'),
  HabitIconChoice(Icons.directions_walk_rounded, 'Walking'),
  HabitIconChoice(Icons.bedtime_rounded, 'Sleep'),
  HabitIconChoice(Icons.restaurant_rounded, 'Food'),
  HabitIconChoice(Icons.fitness_center_rounded, 'Fitness'),
  HabitIconChoice(Icons.spa_rounded, 'Calm'),
  HabitIconChoice(Icons.edit_note_rounded, 'Journaling'),
  HabitIconChoice(Icons.brush_rounded, 'Creativity'),
  HabitIconChoice(Icons.favorite_rounded, 'Kindness'),
  HabitIconChoice(Icons.savings_rounded, 'Saving'),
];

String dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

class Habit {
  final String id;
  final String title;
  final IconData icon;
  final int colorIndex;
  final DayPart dayPart;
  final DateTime createdAt;
  final Set<String> completedDates;

  const Habit({
    required this.id,
    required this.title,
    required this.icon,
    required this.colorIndex,
    required this.dayPart,
    required this.createdAt,
    required this.completedDates,
  });

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isCompletedOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak += 1;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int completionsIn(Iterable<DateTime> days) =>
      days.where(isCompletedOn).length;

  Habit copyWith({
    String? title,
    IconData? icon,
    int? colorIndex,
    DayPart? dayPart,
    Set<String>? completedDates,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      colorIndex: colorIndex ?? this.colorIndex,
      dayPart: dayPart ?? this.dayPart,
      createdAt: createdAt,
      completedDates: completedDates ?? this.completedDates,
    );
  }
}

class HabitDraft {
  final String title;
  final IconData icon;
  final int colorIndex;
  final DayPart dayPart;

  const HabitDraft({
    required this.title,
    required this.icon,
    required this.colorIndex,
    required this.dayPart,
  });
}

class HabitEditorResult {
  final HabitDraft? draft;
  final bool deleted;

  const HabitEditorResult.save(this.draft) : deleted = false;
  const HabitEditorResult.delete()
      : draft = null,
        deleted = true;
}
