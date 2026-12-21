class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;
  final Set<String> completedDays = <String>{};

  bool isDoneOn(DateTime date) => completedDays.contains(dayKey(date));

  bool get isDoneToday => isDoneOn(DateTime.now());

  static String dayKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
