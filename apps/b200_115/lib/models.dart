class WorkoutSet {
  WorkoutSet({required this.id, required this.reps, this.weight});

  final String id;
  int reps;
  double? weight;
  bool completed = false;

  double get volume => reps * (weight ?? 0);
}

class Exercise {
  Exercise({required this.id, required this.name});

  final String id;
  String name;
  final List<WorkoutSet> sets = [];

  int get totalReps => sets.fold(0, (sum, set) => sum + set.reps);

  double get volume =>
      sets.fold(0.0, (sum, set) => sum + set.volume);
}

class Workout {
  Workout({required this.id, required this.name, required this.createdAt});

  final String id;
  String name;
  final DateTime createdAt;
  final List<Exercise> exercises = [];

  int get totalSets => exercises.fold(0, (sum, e) => sum + e.sets.length);

  int get totalReps => exercises.fold(0, (sum, e) => sum + e.totalReps);

  double get volume => exercises.fold(0.0, (sum, e) => sum + e.volume);

  int get completedSets => exercises.fold(
      0, (sum, e) => sum + e.sets.where((s) => s.completed).length);
}
