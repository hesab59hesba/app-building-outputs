class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  String name;
  String emoji;
  final DateTime createdAt;
  final Set<String> completedDates;
}
