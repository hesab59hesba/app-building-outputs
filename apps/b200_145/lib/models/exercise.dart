class Exercise {
  Exercise({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    this.weight,
  });

  final String id;
  final String name;
  final int sets;
  final int reps;
  final double? weight;

  final Set<int> _completedSets = <int>{};

  bool isCompleted(int index) => _completedSets.contains(index);

  int get completedSetsCount => _completedSets.length;

  double get progress => sets == 0 ? 0 : completedSetsCount / sets;

  bool get isDone => sets > 0 && completedSetsCount == sets;

  int get plannedReps => sets * reps;

  int get completedReps => completedSetsCount * reps;

  void toggleSet(int index) {
    if (!_completedSets.remove(index)) {
      _completedSets.add(index);
    }
  }

  void markAll() {
    _completedSets
      ..clear()
      ..addAll(List<int>.generate(sets, (int i) => i));
  }

  void reset() => _completedSets.clear();
}

String formatWeight(double weight) {
  return weight == weight.roundToDouble()
      ? weight.toStringAsFixed(0)
      : weight.toStringAsFixed(1);
}
