class Recipe {
  Recipe({
    required this.id,
    required this.title,
    required this.emoji,
    required this.description,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String emoji;
  final String description;
  final String category;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  bool isFavorite;
}
