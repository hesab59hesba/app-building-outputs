import 'package:flutter/material.dart';

enum HabitTone { indigo, teal, amber, rose, green, sky }

extension HabitToneStyle on HabitTone {
  String get label {
    switch (this) {
      case HabitTone.indigo:
        return 'Indigo';
      case HabitTone.teal:
        return 'Teal';
      case HabitTone.amber:
        return 'Amber';
      case HabitTone.rose:
        return 'Rose';
      case HabitTone.green:
        return 'Green';
      case HabitTone.sky:
        return 'Sky';
    }
  }

  Color get seed {
    switch (this) {
      case HabitTone.indigo:
        return const Color(0xFF4C4DDC);
      case HabitTone.teal:
        return const Color(0xFF00796B);
      case HabitTone.amber:
        return const Color(0xFFA85B00);
      case HabitTone.rose:
        return const Color(0xFFB23A62);
      case HabitTone.green:
        return const Color(0xFF3F6E20);
      case HabitTone.sky:
        return const Color(0xFF00639B);
    }
  }

  Color container(Brightness brightness) {
    if (brightness == Brightness.dark) {
      switch (this) {
        case HabitTone.indigo:
          return const Color(0xFF35359B);
        case HabitTone.teal:
          return const Color(0xFF005046);
        case HabitTone.amber:
          return const Color(0xFF6E3E00);
        case HabitTone.rose:
          return const Color(0xFF7F294E);
        case HabitTone.green:
          return const Color(0xFF2A4F10);
        case HabitTone.sky:
          return const Color(0xFF004A77);
      }
    }
    switch (this) {
      case HabitTone.indigo:
        return const Color(0xFFE1E0FF);
      case HabitTone.teal:
        return const Color(0xFFB5F5E8);
      case HabitTone.amber:
        return const Color(0xFFFFDDB8);
      case HabitTone.rose:
        return const Color(0xFFFFD9E1);
      case HabitTone.green:
        return const Color(0xFFD4F0BE);
      case HabitTone.sky:
        return const Color(0xFFCDE5FF);
    }
  }

  Color onContainer(Brightness brightness) {
    if (brightness == Brightness.dark) {
      switch (this) {
        case HabitTone.indigo:
          return const Color(0xFFE1E0FF);
        case HabitTone.teal:
          return const Color(0xFFB5F5E8);
        case HabitTone.amber:
          return const Color(0xFFFFDDB8);
        case HabitTone.rose:
          return const Color(0xFFFFD9E1);
        case HabitTone.green:
          return const Color(0xFFD4F0BE);
        case HabitTone.sky:
          return const Color(0xFFCDE5FF);
      }
    }
    switch (this) {
      case HabitTone.indigo:
        return const Color(0xFF13135E);
      case HabitTone.teal:
        return const Color(0xFF00201B);
      case HabitTone.amber:
        return const Color(0xFF351F00);
      case HabitTone.rose:
        return const Color(0xFF3E0018);
      case HabitTone.green:
        return const Color(0xFF112600);
      case HabitTone.sky:
        return const Color(0xFF001D33);
    }
  }
}

@immutable
class HabitIconOption {
  const HabitIconOption(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<HabitIconOption> kHabitIconOptions = <HabitIconOption>[
  HabitIconOption(Icons.self_improvement_rounded, 'Stretch or breathe'),
  HabitIconOption(Icons.water_drop_rounded, 'Water'),
  HabitIconOption(Icons.directions_walk_rounded, 'Walk or move'),
  HabitIconOption(Icons.menu_book_rounded, 'Read'),
  HabitIconOption(Icons.bedtime_rounded, 'Sleep or wind down'),
  HabitIconOption(Icons.spa_rounded, 'Self care'),
  HabitIconOption(Icons.fitness_center_rounded, 'Workout'),
  HabitIconOption(Icons.edit_note_rounded, 'Journal'),
  HabitIconOption(Icons.brush_rounded, 'Creative practice'),
  HabitIconOption(Icons.music_note_rounded, 'Music or listening'),
  HabitIconOption(Icons.savings_rounded, 'Saving'),
  HabitIconOption(Icons.local_florist_rounded, 'Time outdoors'),
];

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.iconIndex,
    required this.tone,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int iconIndex;
  final HabitTone tone;
  final DateTime createdAt;

  HabitIconOption get iconOption {
    final index = iconIndex.clamp(0, kHabitIconOptions.length - 1);
    return kHabitIconOptions[index];
  }

  IconData get icon => iconOption.icon;

  Habit copyWith({
    String? name,
    int? iconIndex,
    HabitTone? tone,
    DateTime? createdAt,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      iconIndex: iconIndex ?? this.iconIndex,
      tone: tone ?? this.tone,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
