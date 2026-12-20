import 'package:flutter/material.dart';

int dayKey(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

class HabitIconChoice {
  const HabitIconChoice(this.icon, this.label);

  final IconData icon;
  final String label;
}

const habitIconChoices = <HabitIconChoice>[
  HabitIconChoice(Icons.water_drop_outlined, 'Water'),
  HabitIconChoice(Icons.menu_book_outlined, 'Reading'),
  HabitIconChoice(Icons.directions_walk_outlined, 'Walking'),
  HabitIconChoice(Icons.self_improvement_outlined, 'Mindfulness'),
  HabitIconChoice(Icons.fitness_center_outlined, 'Fitness'),
  HabitIconChoice(Icons.bedtime_outlined, 'Sleep'),
  HabitIconChoice(Icons.brush_outlined, 'Creative'),
  HabitIconChoice(Icons.spa_outlined, 'Wellbeing'),
];

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.createdAt,
    this.completedDays = const <int>{},
  });

  final String id;
  final String name;
  final IconData icon;
  final DateTime createdAt;
  final Set<int> completedDays;

  bool isCompletedOn(DateTime day) => completedDays.contains(dayKey(day));

  Habit copyWith({
    String? name,
    IconData? icon,
    Set<int>? completedDays,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      createdAt: createdAt,
      completedDays: completedDays ?? this.completedDays,
    );
  }
}
