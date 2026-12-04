import 'package:flutter/material.dart';

/// تمرين واحد داخل تصنيف.
class Exercise {
  final String id;
  final String name;
  final String emoji;
  final String target;
  final String description;
  final int defaultSeconds;
  final int kcalPerMinute;

  const Exercise({
    required this.id,
    required this.name,
    required this.emoji,
    required this.target,
    required this.description,
    required this.defaultSeconds,
    required this.kcalPerMinute,
  });
}

/// تصنيف تمارين (مثل: بطن، كارديو...).
class ExerciseCategory {
  final String id;
  final String name;
  final String emoji;
  final Color color;
  final List<Exercise> exercises;

  const ExerciseCategory({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.exercises,
  });
}

/// بند داخل يوم خطة: تمرين + مدة.
class PlanItem {
  final String exerciseId;
  final int seconds;

  const PlanItem(this.exerciseId, this.seconds);
}

/// يوم من أيام الخطة.
class PlanDay {
  final String title;
  final List<PlanItem> items;

  const PlanDay(this.title, this.items);
}

/// خطة جاهزة متكاملة.
class WorkoutPlan {
  final String id;
  final String title;
  final String emoji;
  final String level;
  final String description;
  final List<PlanDay> days;

  const WorkoutPlan({
    required this.id,
    required this.title,
    required this.emoji,
    required this.level,
    required this.description,
    required this.days,
  });
}

/// عنصر تمرين يُمرَّر للمشغّل.
class WorkoutItem {
  final Exercise exercise;
  final int seconds;

  const WorkoutItem({required this.exercise, required this.seconds});
}

/// سجل تمرين مكتمل.
class WorkoutLog {
  final DateTime date;
  final String title;
  final int seconds;
  final int kcal;
  final int exercises;

  const WorkoutLog({
    required this.date,
    required this.title,
    required this.seconds,
    required this.kcal,
    required this.exercises,
  });
}
