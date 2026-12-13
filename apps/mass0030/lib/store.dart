import 'package:flutter/foundation.dart';

import 'models.dart';

/// In-memory state for the workout log.
class WorkoutStore extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];
  int _idCounter = 0;

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  int get exerciseCount => _exercises.length;

  int get totalSets =>
      _exercises.fold(0, (total, exercise) => total + exercise.sets.length);

  int get completedSets => _exercises
      .fold(0, (total, exercise) => total + exercise.completedSets);

  int get totalReps =>
      _exercises.fold(0, (total, exercise) => total + exercise.totalReps);

  Exercise? find(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) {
        return exercise;
      }
    }
    return null;
  }

  String _nextId() => 'id${_idCounter++}';

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _exercises.add(Exercise(id: _nextId(), name: trimmed, sets: const []));
    notifyListeners();
  }

  void renameExercise(String id, String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final index = _exercises.indexWhere((exercise) => exercise.id == id);
    if (index == -1) {
      return;
    }
    _exercises[index] = _exercises[index].copyWith(name: trimmed);
    notifyListeners();
  }

  void removeExercise(String id) {
    _exercises.removeWhere((exercise) => exercise.id == id);
    notifyListeners();
  }

  void addSet(String exerciseId, int reps, double weight) {
    final exercise = find(exerciseId);
    if (exercise == null || reps < 1) {
      return;
    }
    final set = SetEntry(
      id: _nextId(),
      reps: reps,
      weight: weight < 0 ? 0 : weight,
      done: false,
    );
    _replace(exercise, [...exercise.sets, set]);
  }

  void updateSet(String exerciseId, String setId, int reps, double weight) {
    final exercise = find(exerciseId);
    if (exercise == null || reps < 1) {
      return;
    }
    _replace(
      exercise,
      [
        for (final set in exercise.sets)
          if (set.id == setId) set.copyWith(reps: reps, weight: weight) else set,
      ],
    );
  }

  void toggleSet(String exerciseId, String setId) {
    final exercise = find(exerciseId);
    if (exercise == null) {
      return;
    }
    _replace(
      exercise,
      [
        for (final set in exercise.sets)
          if (set.id == setId) set.copyWith(done: !set.done) else set,
      ],
    );
  }

  void removeSet(String exerciseId, String setId) {
    final exercise = find(exerciseId);
    if (exercise == null) {
      return;
    }
    _replace(
      exercise,
      exercise.sets.where((set) => set.id != setId).toList(),
    );
  }

  void clearAll() {
    _exercises.clear();
    notifyListeners();
  }

  void _replace(Exercise old, List<SetEntry> sets) {
    final index = _exercises.indexOf(old);
    if (index == -1) {
      return;
    }
    _exercises[index] = old.copyWith(sets: sets);
    notifyListeners();
  }
}
