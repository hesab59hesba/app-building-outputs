class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.emoji,
    required this.description,
    required this.minutes,
    required this.servings,
    required this.tags,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String name;
  final String emoji;
  final String description;
  final int minutes;
  final int servings;
  final List<String> tags;
  final List<String> ingredients;
  final List<String> steps;

  bool matches(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return true;
    }
    return name.toLowerCase().contains(normalized) ||
        description.toLowerCase().contains(normalized) ||
        tags.any((tag) => tag.toLowerCase().contains(normalized)) ||
        ingredients.any(
          (ingredient) => ingredient.toLowerCase().contains(normalized),
        );
  }
}
