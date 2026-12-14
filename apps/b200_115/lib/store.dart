import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutStore extends ChangeNotifier {
  final List<Workout> _workouts = [];
  int _counter = 0;

  List<Workout> get workouts => List.unmodifiable(_workouts);

  String _nextId(String prefix) => '$prefix-${_counter++}';

  Workout? byId(String id) {
    for (final workout in _workouts) {
      if (workout.id == id) return workout;
    }
    return null;
  }

  Workout addWorkout(String name) {
    final workout = Workout(
      id: _nextId('w'),
      name: name.trim().isEmpty ? 'Untitled workout' : name.trim(),
      createdAt: DateTime.now(),
    );
    _workouts.insert(0, workout);
    notifyListeners();
    return workout;
  }

  void renameWorkout(String workoutId, String name) {
    final workout = byId(workoutId);
    if (workout == null || name.trim().isEmpty) return;
    workout.name = name.trim();
    notifyListeners();
  }

  void removeWorkout(String workoutId) {
    _workouts.removeWhere((w) => w.id == workoutId);
    notifyListeners();
  }

  Exercise? addExercise(String workoutId, String name) {
    final workout = byId(workoutId);
    if (workout == null) return null;
    final exercise = Exercise(
      id: _nextId('e'),
      name: name.trim().isEmpty ? 'Exercise' : name.trim(),
    );
    workout.exercises.add(exercise);
    notifyListeners();
    return exercise;
  }

  void removeExercise(String workoutId, String exerciseId) {
    final workout = byId(workoutId);
    if (workout == null) return;
    workout.exercises.removeWhere((e) => e.id == exerciseId);
    notifyListeners();
  }

  WorkoutSet? addSet(
    String workoutId,
    String exerciseId, {
    required int reps,
    double? weight,
  }) {
    final exercise = _findExercise(workoutId, exerciseId);
    if (exercise == null) return null;
    final set = WorkoutSet(
      id: _nextId('s'),
      reps: reps < 1 ? 1 : reps,
      weight: weight,
    );
    exercise.sets.add(set);
    notifyListeners();
    return set;
  }

  void removeSet(String workoutId, String exerciseId, String setId) {
    final exercise = _findExercise(workoutId, exerciseId);
    if (exercise == null) return;
    exercise.sets.removeWhere((s) => s.id == setId);
    notifyListeners();
  }

  void toggleSet(String workoutId, String exerciseId, String setId) {
    final exercise = _findExercise(workoutId, exerciseId);
    if (exercise == null) return;
    for (final set in exercise.sets) {
      if (set.id == setId) {
        set.completed = !set.completed;
        break;
      }
    }
    notifyListeners();
  }

  Exercise? _findExercise(String workoutId, String exerciseId) {
    final workout = byId(workoutId);
    if (workout == null) return null;
    for (final exercise in workout.exercises) {
      if (exercise.id == exerciseId) return exercise;
    }
    return null;
  }
}
