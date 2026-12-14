class Ids {
  static int _counter = 0;

  static String next(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_counter++}';
}

class WorkoutSet {
  WorkoutSet({this.reps = 10, this.weight = 0, this.completed = false});

  int reps;
  double weight;
  bool completed;
}

class Exercise {
  Exercise({required this.id, required this.name, List<WorkoutSet>? sets})
      : sets = sets ?? <WorkoutSet>[];

  final String id;
  final String name;
  final List<WorkoutSet> sets;

  int get totalReps => sets.fold(0, (sum, set) => sum + set.reps);

  int get completedSets => sets.where((set) => set.completed).length;

  double get volume =>
      sets.fold(0.0, (sum, set) => sum + set.reps * set.weight);
}

class Workout {
  Workout({
    required this.id,
    required this.name,
    required this.date,
    List<Exercise>? exercises,
  }) : exercises = exercises ?? <Exercise>[];

  final String id;
  final String name;
  final DateTime date;
  final List<Exercise> exercises;

  int get totalSets =>
      exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get completedSets => exercises.fold(
        0,
        (sum, exercise) => sum + exercise.completedSets,
      );

  int get totalReps =>
      exercises.fold(0, (sum, exercise) => sum + exercise.totalReps);

  double get volume =>
      exercises.fold(0.0, (sum, exercise) => sum + exercise.volume);
}

String formatWeight(double weight) {
  if (weight == weight.roundToDouble()) {
    return weight.toStringAsFixed(0);
  }
  return weight.toStringAsFixed(1);
}

String formatDateTime(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour < 12 ? 'AM' : 'PM';
  return '${months[date.month - 1]} ${date.day}, ${date.year} · '
      '$hour:$minute $period';
}
