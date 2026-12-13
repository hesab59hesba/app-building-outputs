import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  final List<Recipe> _recipes = [
    const Recipe(
      id: 'r1',
      title: 'Classic Pancakes',
      emoji: '🥞',
      description: 'Fluffy weekend pancakes that come together in one bowl.',
      ingredients: [
        '1 1/2 cups flour',
        '2 tbsp sugar',
        '1 tbsp baking powder',
        '1 1/4 cups milk',
        '1 egg',
        '2 tbsp melted butter',
      ],
      steps: [
        'Whisk the dry ingredients together.',
        'Add milk, egg, and butter; whisk until smooth.',
        'Pour onto a hot griddle and flip when bubbles form.',
        'Serve warm with syrup.',
      ],
    ),
    const Recipe(
      id: 'r2',
      title: 'Weeknight Pasta',
      emoji: '🍝',
      description: 'A garlicky tomato pasta ready in under 25 minutes.',
      ingredients: [
        '200 g spaghetti',
        '3 cloves garlic',
        '1 can crushed tomatoes',
        '2 tbsp olive oil',
        'Fresh basil',
        'Grated parmesan',
      ],
      steps: [
        'Boil the pasta until al dente.',
        'Sizzle garlic in olive oil, add tomatoes, and simmer 10 minutes.',
        'Toss pasta with the sauce.',
        'Finish with basil and parmesan.',
      ],
    ),
    const Recipe(
      id: 'r3',
      title: 'Garden Salad',
      emoji: '🥗',
      description: 'A crisp, bright salad for any side dish.',
      ingredients: [
        'Mixed greens',
        'Cherry tomatoes',
        'Cucumber',
        'Red onion',
        'Olive oil',
        'Lemon juice',
      ],
      steps: [
        'Chop the vegetables.',
        'Toss everything in a large bowl.',
        'Dress with oil and lemon, then season with salt.',
      ],
    ),
    const Recipe(
      id: 'r4',
      title: 'Miso Noodle Soup',
      emoji: '🍜',
      description: 'A cozy 15-minute soup with a rich miso broth.',
      ingredients: [
        '3 cups vegetable stock',
        '2 tbsp white miso',
        'Ramen noodles',
        'Soft-boiled egg',
        'Scallions',
        'Nori',
      ],
      steps: [
        'Warm the stock and whisk in the miso.',
        'Cook the noodles separately.',
        'Assemble noodles, broth, egg, scallions, and nori.',
      ],
    ),
    const Recipe(
      id: 'r5',
      title: 'Chocolate Cake',
      emoji: '🍰',
      description: 'A single-layer chocolate cake with glossy frosting.',
      ingredients: [
        '1 1/2 cups flour',
        '1 cup cocoa powder',
        '1 1/2 cups sugar',
        '2 eggs',
        '1 cup buttermilk',
        '1/2 cup softened butter',
      ],
      steps: [
        'Cream butter and sugar, then beat in the eggs.',
        'Alternate dry ingredients with buttermilk.',
        'Bake at 350°F for 30 minutes.',
        'Cool completely, then frost.',
      ],
    ),
  ];

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) return;
    final recipe = _recipes[index];
    _recipes[index] = recipe.copyWith(isFavorite: !recipe.isFavorite);
    notifyListeners();
  }

  void add(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void remove(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }
}
