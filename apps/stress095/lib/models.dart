import 'package:flutter/foundation.dart';

/// A single working set: reps performed at a given weight (kg).
class ExerciseSet {
  ExerciseSet({required this.reps, required this.weight});

  final int reps;
  final double weight;
  bool done = false;

  String get label {
    if (weight <= 0) return '$reps x bodyweight';
    final kg = weight == weight.roundToDouble()
        ? weight.toStringAsFixed(0)
        : weight.toStringAsFixed(1);
    return '$reps x ${kg}kg';
  }
}

/// An exercise performed during the session, holding its sets.
class Exercise {
  Exercise({required this.name});

  final String name;
  final List<ExerciseSet> sets = [];
}

/// In-memory store for the current workout session.
class WorkoutLog extends ChangeNotifier {
  WorkoutLog() {
    _exercises.addAll([
      Exercise(name: 'Back Squat')
        ..sets.addAll([
          ExerciseSet(reps: 8, weight: 60),
          ExerciseSet(reps: 8, weight: 60),
          ExerciseSet(reps: 6, weight: 70),
        ]),
      Exercise(name: 'Bench Press')
        ..sets.addAll([
          ExerciseSet(reps: 10, weight: 40),
          ExerciseSet(reps: 10, weight: 40),
        ]),
    ]);
  }

  final List<Exercise> _exercises = [];

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  int get totalSets => _exercises.fold(0, (count, e) => count + e.sets.length);

  int get completedSets => _exercises.fold(
      0, (count, e) => count + e.sets.where((s) => s.done).length);

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(Exercise(name: trimmed));
    notifyListeners();
  }

  void removeExercise(Exercise exercise) {
    _exercises.remove(exercise);
    notifyListeners();
  }

  void addSet(Exercise exercise, int reps, double weight) {
    exercise.sets.add(ExerciseSet(reps: reps, weight: weight));
    notifyListeners();
  }

  void toggleSet(ExerciseSet set) {
    set.done = !set.done;
    notifyListeners();
  }
}
