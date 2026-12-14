import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutLog extends ChangeNotifier {
  WorkoutLog({List<Workout>? workouts}) : _workouts = workouts ?? <Workout>[];

  factory WorkoutLog.seeded() {
    return WorkoutLog(
      workouts: [
        Workout(
          id: Ids.next('workout'),
          name: 'Push Day',
          date: DateTime.now().subtract(const Duration(hours: 3)),
          exercises: [
            Exercise(
              id: Ids.next('exercise'),
              name: 'Bench Press',
              sets: [
                WorkoutSet(reps: 10, weight: 40, completed: true),
                WorkoutSet(reps: 8, weight: 45, completed: true),
                WorkoutSet(reps: 6, weight: 50),
              ],
            ),
            Exercise(
              id: Ids.next('exercise'),
              name: 'Overhead Press',
              sets: [
                WorkoutSet(reps: 12, weight: 20, completed: true),
                WorkoutSet(reps: 10, weight: 22.5),
              ],
            ),
            Exercise(
              id: Ids.next('exercise'),
              name: 'Triceps Pushdown',
              sets: [
                WorkoutSet(reps: 15, weight: 15, completed: true),
                WorkoutSet(reps: 15, weight: 15, completed: true),
              ],
            ),
          ],
        ),
      ],
    );
  }

  final List<Workout> _workouts;

  List<Workout> get workouts => List.unmodifiable(_workouts);

  Workout? workoutById(String id) {
    for (final workout in _workouts) {
      if (workout.id == id) {
        return workout;
      }
    }
    return null;
  }

  void addWorkout(Workout workout) {
    _workouts.insert(0, workout);
    notifyListeners();
  }

  void removeWorkout(String id) {
    _workouts.removeWhere((workout) => workout.id == id);
    notifyListeners();
  }

  void clear() {
    if (_workouts.isEmpty) {
      return;
    }
    _workouts.clear();
    notifyListeners();
  }

  void toggleSet(String workoutId, String exerciseId, int setIndex) {
    final workout = workoutById(workoutId);
    if (workout == null) {
      return;
    }
    for (final exercise in workout.exercises) {
      if (exercise.id == exerciseId &&
          setIndex >= 0 &&
          setIndex < exercise.sets.length) {
        exercise.sets[setIndex].completed = !exercise.sets[setIndex].completed;
        notifyListeners();
        return;
      }
    }
  }
}
