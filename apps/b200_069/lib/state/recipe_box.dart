import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox() : _recipes = List<Recipe>.of(_seedRecipes());

  final List<Recipe> _recipes;

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);

  List<String> get categories {
    final values = <String>{for (final recipe in _recipes) recipe.category};
    return values.toList()..sort();
  }

  Recipe? findById(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) {
      return;
    }
    _recipes[index] =
        _recipes[index].copyWith(isFavorite: !_recipes[index].isFavorite);
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void removeRecipe(String id) {
    final removed = _recipes.any((recipe) => recipe.id == id);
    if (!removed) {
      return;
    }
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }
}

List<Recipe> _seedRecipes() {
  return const [
    Recipe(
      id: 'lemon-salmon',
      title: 'Lemon Garlic Salmon',
      description:
          'Flaky salmon seared in a bright lemon-garlic butter with fresh herbs.',
      category: 'Dinner',
      emoji: '🐟',
      minutes: 25,
      servings: 2,
      isFavorite: true,
      ingredients: [
        '2 salmon fillets',
        '2 tbsp butter',
        '3 garlic cloves, minced',
        '1 lemon, juiced and sliced',
        '1 tbsp chopped parsley',
        'Salt and black pepper',
      ],
      steps: [
        'Pat the salmon dry and season both sides with salt and pepper.',
        'Melt butter in a skillet over medium-high heat and sear the salmon for 4 minutes per side.',
        'Add garlic and lemon juice, spoon the pan sauce over the fish, and cook for 1 minute more.',
        'Finish with parsley and lemon slices before serving.',
      ],
    ),
    Recipe(
      id: 'oat-pancakes',
      title: 'Sunrise Oat Pancakes',
      description:
          'Golden, fluffy pancakes with oats, cinnamon, and a little maple warmth.',
      category: 'Breakfast',
      emoji: '🥞',
      minutes: 20,
      servings: 3,
      isFavorite: true,
      ingredients: [
        '1 cup rolled oats',
        '1 cup buttermilk',
        '2 eggs',
        '1 banana, mashed',
        '1 tsp cinnamon',
        '1 tsp baking powder',
        'Maple syrup, for serving',
      ],
      steps: [
        'Blend the oats into a rough flour, then stir in the buttermilk and eggs.',
        'Fold in the banana, cinnamon, and baking powder until just combined.',
        'Cook small ladlefuls on a buttered skillet until bubbles form, then flip.',
        'Stack high and serve with maple syrup and fruit.',
      ],
    ),
    Recipe(
      id: 'tomato-pasta',
      title: 'Roasted Tomato Pasta',
      description:
          'Jammy roasted tomatoes tossed with garlic, basil, and rigatoni.',
      category: 'Dinner',
      emoji: '🍝',
      minutes: 35,
      servings: 4,
      ingredients: [
        '12 oz rigatoni',
        '2 pints cherry tomatoes',
        '4 garlic cloves, sliced',
        '3 tbsp olive oil',
        '1 handful fresh basil',
        'Parmesan, grated',
      ],
      steps: [
        'Heat the oven to 425°F and toss the tomatoes with garlic, olive oil, and salt.',
        'Roast for 25 minutes until the tomatoes burst and caramelize.',
        'Boil the pasta until al dente, reserving a splash of pasta water.',
        'Toss the pasta with the tomatoes, pasta water, and basil, then finish with parmesan.',
      ],
    ),
    Recipe(
      id: 'green-salad',
      title: 'Green Goddess Salad',
      description:
          'Crunchy greens, cucumber, and avocado in a herby buttermilk dressing.',
      category: 'Lunch',
      emoji: '🥗',
      minutes: 15,
      servings: 2,
      ingredients: [
        '4 cups mixed greens',
        '1 avocado, sliced',
        '1 cucumber, sliced',
        '1/2 cup buttermilk',
        '1/2 cup mixed herbs',
        '1 tbsp lemon juice',
      ],
      steps: [
        'Blend buttermilk, herbs, lemon juice, and a pinch of salt until smooth.',
        'Arrange the greens, cucumber, and avocado in a wide bowl.',
        'Drizzle generously with the green dressing and serve right away.',
      ],
    ),
    Recipe(
      id: 'apple-crumble',
      title: 'Spiced Apple Crumble',
      description:
          'Soft cinnamon apples under a crisp oat topping that begs for cream.',
      category: 'Dessert',
      emoji: '🍎',
      minutes: 45,
      servings: 6,
      ingredients: [
        '5 apples, peeled and sliced',
        '2 tbsp brown sugar',
        '1 tsp cinnamon',
        '1 cup oats',
        '1/2 cup flour',
        '6 tbsp cold butter, cubed',
        'Vanilla cream, for serving',
      ],
      steps: [
        'Heat the oven to 375°F and butter a baking dish.',
        'Toss apples with brown sugar and cinnamon, then spread in the dish.',
        'Rub oats, flour, and butter together until crumbly and scatter over the fruit.',
        'Bake for 30 minutes until golden, then rest for 5 minutes and serve warm.',
      ],
    ),
    Recipe(
      id: 'mushroom-toast',
      title: 'Creamy Mushroom Toast',
      description:
          'Buttery thyme mushrooms piled onto crisp sourdough toast.',
      category: 'Lunch',
      emoji: '🍄',
      minutes: 15,
      servings: 2,
      ingredients: [
        '2 thick slices sourdough',
        '8 oz cremini mushrooms, sliced',
        '2 tbsp butter',
        '1 garlic clove, grated',
        '1 tsp fresh thyme',
        '2 tbsp creme fraiche',
      ],
      steps: [
        'Toast the sourdough until deeply golden.',
        'Sauté the mushrooms in butter over high heat until browned and tender.',
        'Add garlic, thyme, and creme fraiche, and simmer for 2 minutes.',
        'Pile the mushrooms onto the toast and finish with flaky salt.',
      ],
    ),
  ];
}
