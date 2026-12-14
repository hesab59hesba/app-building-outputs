class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.emoji,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.description,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final String emoji;
  final String category;
  final int minutes;
  final int servings;
  final String description;
  final List<String> ingredients;
  final List<String> steps;

  String get timeLabel {
    if (minutes < 60) {
      return '$minutes min';
    }
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0 ? '$hours hr' : '$hours hr $rest min';
  }
}
