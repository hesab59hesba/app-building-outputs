DateTime normalizeDay(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    Set<DateTime>? completions,
  }) : completions = completions ?? <DateTime>{};

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;
  final Set<DateTime> completions;

  bool isDoneOn(DateTime day) {
    return completions.contains(normalizeDay(day));
  }
}
