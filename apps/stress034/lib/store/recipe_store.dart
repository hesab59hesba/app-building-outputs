import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  final List<Recipe> _recipes = _seedRecipes();
  final Set<int> _favorites = {0, 3};

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  int get favoriteCount => _favorites.length;

  bool isFavorite(int id) => _favorites.contains(id);

  Recipe? recipeById(int id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  void toggleFavorite(int id) {
    if (!_favorites.add(id)) _favorites.remove(id);
    notifyListeners();
  }

  List<Recipe> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return recipes;
    return recipes
        .where(
          (r) =>
              r.title.toLowerCase().contains(q) ||
              r.description.toLowerCase().contains(q) ||
              r.ingredients.any((i) => i.toLowerCase().contains(q)),
        )
        .toList();
  }

  Recipe addRecipe({
    required String title,
    required String description,
    required List<String> ingredients,
    required List<String> steps,
    int minutes = 30,
    int servings = 2,
    String emoji = '🍽️',
  }) {
    final recipe = Recipe(
      id: _recipes.map((r) => r.id).fold(0, (a, b) => a > b ? a : b) + 1,
      title: title.trim(),
      emoji: emoji,
      description: description.trim(),
      minutes: minutes,
      servings: servings,
      ingredients: List.unmodifiable(ingredients),
      steps: List.unmodifiable(steps),
    );
    _recipes.insert(0, recipe);
    notifyListeners();
    return recipe;
  }
}

List<Recipe> _seedRecipes() {
  return const [
    Recipe(
      id: 1,
      title: 'Garlic Butter Pasta',
      emoji: '🍝',
      description:
          'A 15-minute weeknight pasta with a silky garlic butter sauce and a flurry of parmesan.',
      minutes: 15,
      servings: 2,
      ingredients: [
        '200 g spaghetti',
        '4 tbsp butter',
        '4 cloves garlic, sliced',
        '50 g parmesan, grated',
        'Salt and black pepper',
        'Fresh parsley',
      ],
      steps: [
        'Boil the spaghetti in salted water until al dente.',
        'Melt the butter in a wide pan and gently cook the garlic until fragrant.',
        'Toss the pasta into the butter with a splash of pasta water.',
        'Off the heat, stir in the parmesan until glossy.',
        'Season and finish with chopped parsley.',
      ],
    ),
    Recipe(
      id: 2,
      title: 'Overnight Oats',
      emoji: '🥣',
      description:
          'Creamy make-ahead breakfast oats that soften overnight and take minutes to assemble.',
      minutes: 10,
      servings: 1,
      ingredients: [
        '50 g rolled oats',
        '120 ml milk of choice',
        '1 tbsp chia seeds',
        '1 tbsp honey',
        'Half a banana, sliced',
        'Handful of berries',
      ],
      steps: [
        'Stir the oats, chia, milk and honey together in a jar.',
        'Layer in the banana slices.',
        'Seal and refrigerate overnight.',
        'Top with berries before serving.',
      ],
    ),
    Recipe(
      id: 3,
      title: 'Sheet-Pan Salmon',
      emoji: '🐟',
      description:
          'One tray, one oven: flaky salmon and charred vegetables roasted together in 25 minutes.',
      minutes: 25,
      servings: 2,
      ingredients: [
        '2 salmon fillets',
        '300 g baby potatoes, halved',
        '2 heads broccoli',
        '2 tbsp olive oil',
        '1 lemon',
        'Smoked paprika, salt, pepper',
      ],
      steps: [
        'Heat the oven to 200°C and toss the potatoes with oil and paprika.',
        'Roast the potatoes for 15 minutes on a lined tray.',
        'Add salmon and broccoli, drizzle with oil, roast 10 more minutes.',
        'Squeeze over lemon and serve straight from the tray.',
      ],
    ),
    Recipe(
      id: 4,
      title: 'Avocado Toast',
      emoji: '🥑',
      description:
          'Crunchy sourdough, lemony smashed avocado and chili flakes — the five-minute classic.',
      minutes: 5,
      servings: 1,
      ingredients: [
        '2 slices sourdough',
        '1 ripe avocado',
        'Juice of half a lemon',
        'Chili flakes',
        'Olive oil and flaky salt',
      ],
      steps: [
        'Toast the sourdough until deeply golden.',
        'Smash the avocado with lemon juice and salt.',
        'Spread on the toast, drizzle with olive oil.',
        'Finish with chili flakes.',
      ],
    ),
    Recipe(
      id: 5,
      title: 'Veggie Stir-Fry',
      emoji: '🥦',
      description:
          'A fast, high-heat stir-fry with crisp vegetables and a glossy soy-ginger glaze.',
      minutes: 20,
      servings: 3,
      ingredients: [
        '1 broccoli crown, floreted',
        '2 carrots, sliced',
        '1 bell pepper',
        '150 g snap peas',
        '3 tbsp soy sauce',
        '1 tbsp grated ginger',
        '1 tsp cornstarch',
        'Cooked rice, to serve',
      ],
      steps: [
        'Whisk the soy sauce, ginger, cornstarch and a splash of water.',
        'Stir-fry the hardest vegetables first over high heat.',
        'Add the remaining vegetables and keep everything moving.',
        'Pour in the sauce and toss until it coats and thickens.',
        'Serve over hot rice.',
      ],
    ),
    Recipe(
      id: 6,
      title: 'Berry Smoothie Bowl',
      emoji: '🫐',
      description:
          'A thick, frosty blended bowl piled high with fruit, seeds and granola for crunch.',
      minutes: 10,
      servings: 1,
      ingredients: [
        '150 g frozen mixed berries',
        '1 frozen banana',
        '100 ml yogurt',
        '2 tbsp granola',
        '1 tbsp pumpkin seeds',
        'Extra fruit, to top',
      ],
      steps: [
        'Blend the berries, banana and yogurt until very thick.',
        'Scrape into a chilled bowl.',
        'Arrange granola, seeds and fruit on top in rows.',
        'Eat immediately with a spoon.',
      ],
    ),
  ];
}
