String dayKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime parseDayKey(String key) {
  final parts = key.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    DateTime? createdAt,
    Iterable<DateTime>? completions,
  })  : createdAt = dateOnly(createdAt ?? DateTime.now()),
        _completions = {
          for (final date in completions ?? const <DateTime>[]) dayKey(date),
        };

  final String id;
  String name;
  String emoji;
  int colorIndex;
  final DateTime createdAt;
  final Set<String> _completions;

  Set<String> get completionKeys => Set.unmodifiable(_completions);

  int get totalCheckIns => _completions.length;

  bool isDone(DateTime date) => _completions.contains(dayKey(date));

  void setDone(DateTime date, bool done) {
    final key = dayKey(date);
    if (done) {
      _completions.add(key);
    } else {
      _completions.remove(key);
    }
  }
}
