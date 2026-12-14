import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutStore extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];
  final List<WorkoutSession> _history = <WorkoutSession>[];
  int _nextExerciseId = 1;

  List<Exercise> get exercises => List<Exercise>.unmodifiable(_exercises);

  List<WorkoutSession> get history =>
      List<WorkoutSession>.unmodifiable(_history);

  bool get isEmpty => _exercises.isEmpty;

  int get totalSets =>
      _exercises.fold(0, (total, exercise) => total + exercise.totalSets);

  int get completedSets =>
      _exercises.fold(0, (total, exercise) => total + exercise.completedSets);

  double get volume =>
      _exercises.fold(0.0, (total, exercise) => total + exercise.volume);

  bool get hasCompletedSets => completedSets > 0;

  void addExercise({
    required String name,
    required int setsCount,
    required int reps,
    required double weight,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty || setsCount < 1) {
      return;
    }
    _exercises.add(
      Exercise(
        id: 'exercise-${_nextExerciseId++}',
        name: trimmedName,
        sets: List<ExerciseSet>.generate(
          setsCount,
          (_) => ExerciseSet(reps: reps, weight: weight),
        ),
      ),
    );
    notifyListeners();
  }

  void removeExercise(String id) {
    _exercises.removeWhere((exercise) => exercise.id == id);
    notifyListeners();
  }

  void toggleSet(String id, int index) {
    final exercise = _exerciseById(id);
    if (exercise == null || index < 0 || index >= exercise.sets.length) {
      return;
    }
    final set = exercise.sets[index];
    set.completed = !set.completed;
    notifyListeners();
  }

  void addSet(String id) {
    final exercise = _exerciseById(id);
    if (exercise == null) {
      return;
    }
    final last = exercise.sets.isEmpty ? null : exercise.sets.last;
    exercise.sets.add(
      ExerciseSet(reps: last?.reps ?? 8, weight: last?.weight ?? 20),
    );
    notifyListeners();
  }

  void removeLastSet(String id) {
    final exercise = _exerciseById(id);
    if (exercise == null || exercise.sets.length <= 1) {
      return;
    }
    exercise.sets.removeLast();
    notifyListeners();
  }

  void finishWorkout() {
    if (_exercises.isEmpty) {
      return;
    }
    final records = _exercises
        .map(
          (exercise) => ExerciseRecord(
            name: exercise.name,
            totalSets: exercise.totalSets,
            completedSets: exercise.completedSets,
            volume: exercise.volume,
            repsLabel: exercise.repsLabel,
          ),
        )
        .toList(growable: false);
    _history.insert(
      0,
      WorkoutSession(finishedAt: DateTime.now(), exercises: records),
    );
    _exercises.clear();
    notifyListeners();
  }

  void clearWorkout() {
    _exercises.clear();
    notifyListeners();
  }

  Exercise? _exerciseById(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) {
        return exercise;
      }
    }
    return null;
  }
}
