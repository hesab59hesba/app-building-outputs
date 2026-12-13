import 'package:flutter/foundation.dart';

import '../models/workout.dart';

/// In-memory store for the workout log.
class WorkoutStore extends ChangeNotifier {
  final List<Workout> _workouts = [];
  int _nextId = 1;

  WorkoutStore() {
    _workouts.addAll([
      const Workout(
          id: 'seed-1', name: 'Back Squat', sets: 5, reps: 5, weightKg: 80),
      const Workout(
          id: 'seed-2', name: 'Bench Press', sets: 3, reps: 8, weightKg: 60),
      const Workout(id: 'seed-3', name: 'Pull-Ups', sets: 3, reps: 10),
    ]);
  }

  List<Workout> get workouts => List.unmodifiable(_workouts);

  int get totalSets => _workouts.fold(0, (sum, w) => sum + w.sets);
  int get doneSets => _workouts.fold(0, (sum, w) => sum + w.completedSets);
  int get doneReps => _workouts.fold(0, (sum, w) => sum + w.repsDone);

  void addWorkout({
    required String name,
    required int sets,
    required int reps,
    int? weightKg,
  }) {
    _workouts.add(Workout(
      id: 'w${_nextId++}',
      name: name.trim(),
      sets: sets,
      reps: reps,
      weightKg: weightKg,
    ));
    notifyListeners();
  }

  void removeWorkout(String id) {
    _workouts.removeWhere((w) => w.id == id);
    notifyListeners();
  }

  void completeSet(String id) {
    _update(id, (w) {
      if (w.completedSets >= w.sets) return w;
      return w.copyWith(completedSets: w.completedSets + 1);
    });
  }

  void undoSet(String id) {
    _update(id, (w) {
      if (w.completedSets <= 0) return w;
      return w.copyWith(completedSets: w.completedSets - 1);
    });
  }

  void _update(String id, Workout Function(Workout workout) update) {
    final index = _workouts.indexWhere((w) => w.id == id);
    if (index == -1) return;
    _workouts[index] = update(_workouts[index]);
    notifyListeners();
  }
}
