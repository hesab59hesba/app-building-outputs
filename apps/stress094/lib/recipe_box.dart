import 'package:flutter/foundation.dart';

import 'models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox() {
    _recipes.addAll(_seedRecipes);
  }

  final List<Recipe> _recipes = [];
  String _query = '';

  String get query => _query;

  List<Recipe> get recipes {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return List.unmodifiable(_recipes);
    return List.unmodifiable(
      _recipes.where((r) => r.title.toLowerCase().contains(q)),
    );
  }

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final recipe = _recipes[index];
    _recipes[index] = recipe.copyWith(isFavorite: !recipe.isFavorite);
    notifyListeners();
  }

  Recipe addRecipe({
    required String emoji,
    required String title,
    required String description,
    required List<String> ingredients,
    required List<String> steps,
  }) {
    final recipe = Recipe(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      emoji: emoji.isEmpty ? '🍲' : emoji,
      title: title.trim(),
      description: description.trim(),
      ingredients: ingredients,
      steps: steps,
    );
    _recipes.insert(0, recipe);
    notifyListeners();
    return recipe;
  }

  static const List<Recipe> _seedRecipes = [
    Recipe(
      id: 'r1',
      emoji: '🍝',
      title: 'Spaghetti Aglio e Olio',
      description: 'A fast, garlicky pasta that comes together in 15 minutes.',
      ingredients: [
        '400 g spaghetti',
        '6 garlic cloves, thinly sliced',
        '1/2 cup olive oil',
        '1 tsp chili flakes',
        'Handful of parsley, chopped',
        'Salt to taste',
      ],
      steps: [
        'Boil the spaghetti in well-salted water until al dente.',
        'Warm the olive oil with the garlic and chili over low heat.',
        'Toss the drained pasta in the oil with a splash of pasta water.',
        'Finish with parsley, salt, and a drizzle of raw olive oil.',
      ],
    ),
    Recipe(
      id: 'r2',
      emoji: '🥞',
      title: 'Fluffy Buttermilk Pancakes',
      description: 'Weekend stack with a tall, tender crumb.',
      ingredients: [
        '2 cups flour',
        '2 tbsp sugar',
        '2 tsp baking powder',
        '1/2 tsp baking soda',
        '2 cups buttermilk',
        '2 eggs',
        '3 tbsp melted butter',
      ],
      steps: [
        'Whisk the dry ingredients in a large bowl.',
        'Beat the buttermilk, eggs, and melted butter together.',
        'Fold the wet mix into the dry until just combined; lumps are fine.',
        'Cook 1/4-cup rounds on a buttered griddle until bubbles pop, then flip.',
      ],
    ),
    Recipe(
      id: 'r3',
      emoji: '🍜',
      title: 'Weeknight Miso Ramen',
      description: 'A 20-minute bowl with a rich, savory broth.',
      ingredients: [
        '2 portions ramen noodles',
        '3 tbsp white miso paste',
        '4 cups chicken or vegetable stock',
        '2 cloves garlic, grated',
        '1 tsp grated ginger',
        '1 soft-boiled egg',
        'Scallions and corn to finish',
      ],
      steps: [
        'Sizzle the garlic and ginger in a saucepan.',
        'Add the stock and whisk in the miso; never let it boil hard.',
        'Cook the noodles separately and divide between bowls.',
        'Ladle over the broth and top with egg, scallions, and corn.',
      ],
    ),
    Recipe(
      id: 'r4',
      emoji: '🥗',
      title: 'Lemon Chickpea Salad',
      description: 'A bright, protein-packed lunch that keeps well.',
      ingredients: [
        '2 cans chickpeas, drained',
        '1 cucumber, diced',
        'Cherry tomatoes, halved',
        '1/2 red onion, thinly sliced',
        'Juice of 1 lemon',
        '3 tbsp olive oil',
        'Feta and mint to finish',
      ],
      steps: [
        'Rinse the chickpeas and pat them dry.',
        'Toss everything in a big bowl with lemon juice and olive oil.',
        'Season generously with salt and pepper.',
        'Rest 10 minutes so the onion mellows before serving.',
      ],
    ),
    Recipe(
      id: 'r5',
      emoji: '🍫',
      title: 'One-Bowl Brownies',
      description: 'Fudgy middles, crackly tops, one dirty bowl.',
      ingredients: [
        '1/2 cup butter, melted',
        '1 cup sugar',
        '2 eggs',
        '1 tsp vanilla',
        '1/3 cup cocoa powder',
        '1/2 cup flour',
        'Pinch of salt',
      ],
      steps: [
        'Whisk the butter, sugar, eggs, and vanilla until glossy.',
        'Sift in the cocoa, flour, and salt; fold until just mixed.',
        'Spread in a lined 8x8 pan.',
        'Bake at 175°C for 22-25 minutes and cool before slicing.',
      ],
    ),
  ];
}
