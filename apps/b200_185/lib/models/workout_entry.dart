/// A single logged exercise entry: how many sets and reps were performed,
/// with an optional weight per rep.
class WorkoutEntry {
  const WorkoutEntry({
    required this.id,
    required this.exercise,
    required this.sets,
    required this.reps,
    this.weight,
    required this.createdAt,
  });

  final String id;
  final String exercise;
  final int sets;
  final int reps;
  final double? weight;
  final DateTime createdAt;

  /// Total number of repetitions performed for this entry.
  int get totalReps => sets * reps;

  /// Total weight moved (sets x reps x weight), or zero when bodyweight only.
  double get volume => weight == null ? 0 : totalReps * weight!;

  /// Human-readable weight, e.g. `40 kg` or `42.5 kg`, or null when absent.
  String? get weightLabel {
    final value = weight;
    if (value == null) return null;
    final rounded = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
    return '$rounded kg';
  }
}

/// Data collected from the "add exercise" form before it becomes a
/// [WorkoutEntry].
class WorkoutDraft {
  const WorkoutDraft({
    required this.exercise,
    required this.sets,
    required this.reps,
    this.weight,
  });

  final String exercise;
  final int sets;
  final int reps;
  final double? weight;
}
