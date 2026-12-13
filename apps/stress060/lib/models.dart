import 'package:flutter/foundation.dart';

/// A single performed set: reps and an optional weight.
class WorkoutSet {
  WorkoutSet({required this.reps, this.weightKg});

  final int reps;
  final double? weightKg;

  String get weightLabel {
    final w = weightKg;
    if (w == null) return '';
    final isWhole = w == w.roundToDouble();
    return '${isWhole ? w.toStringAsFixed(0) : w.toStringAsFixed(1)} kg';
  }
}

/// An exercise with a target number of sets and reps, plus logged sets.
class Exercise {
  Exercise({
    required this.id,
    required this.name,
    required this.targetSets,
    required this.targetReps,
  }) : sets = <WorkoutSet>[];

  final String id;
  final String name;
  final int targetSets;
  final int targetReps;
  final List<WorkoutSet> sets;

  bool get complete => sets.length >= targetSets;
}

/// The value captured by the "new exercise" form.
class NewExerciseInput {
  const NewExerciseInput({
    required this.name,
    required this.targetSets,
    required this.targetReps,
  });

  final String name;
  final int targetSets;
  final int targetReps;
}

/// The value captured by the "log a set" form.
class LoggedSetInput {
  const LoggedSetInput({required this.reps, this.weightKg});

  final int reps;
  final double? weightKg;
}

/// In-memory workout log holding all exercises and notifying listeners.
class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];
  int _nextId = 0;

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  Exercise? byId(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }

  void addExercise(String name, int targetSets, int targetReps) {
    _exercises.add(Exercise(
      id: 'exercise-${_nextId++}',
      name: name.trim(),
      targetSets: targetSets,
      targetReps: targetReps,
    ));
    notifyListeners();
  }

  void removeExercise(String id) {
    _exercises.removeWhere((exercise) => exercise.id == id);
    notifyListeners();
  }

  void logSet(String exerciseId, int reps, double? weightKg) {
    final exercise = byId(exerciseId);
    if (exercise == null) return;
    exercise.sets.add(WorkoutSet(reps: reps, weightKg: weightKg));
    notifyListeners();
  }

  void removeSet(String exerciseId, int index) {
    final exercise = byId(exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) return;
    exercise.sets.removeAt(index);
    notifyListeners();
  }
}
