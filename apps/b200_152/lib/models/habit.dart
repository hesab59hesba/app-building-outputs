class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Set<String> completedDays;

  static String keyFor(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  bool isCompletedOn(DateTime date) => completedDays.contains(keyFor(date));

  bool get isCompletedToday => isCompletedOn(DateTime.now());

  int get streak {
    var count = 0;
    var day = DateTime.now();
    if (!isCompletedOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    while (isCompletedOn(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }
}
