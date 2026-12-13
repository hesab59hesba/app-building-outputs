import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() {
    _recipes = _seedRecipes();
  }

  late final List<Recipe> _recipes;
  final Set<String> _favoriteIds = {};

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  bool isFavorite(String id) => _favoriteIds.contains(id);

  Recipe? recipeById(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  void toggleFavorite(String id) {
    if (!_favoriteIds.add(id)) {
      _favoriteIds.remove(id);
    }
    notifyListeners();
  }

  List<Recipe> _seedRecipes() {
    return const [
      Recipe(
        id: 'pancakes',
        title: 'Fluffy Pancakes',
        emoji: '🥞',
        description: 'A weekend classic that stacks tall and soaks up syrup.',
        minutes: 25,
        servings: 4,
        ingredients: [
          '2 cups all-purpose flour',
          '2 tbsp sugar',
          '2 tsp baking powder',
          '1/2 tsp salt',
          '2 eggs',
          '1 3/4 cups milk',
          '2 tbsp melted butter',
        ],
        steps: [
          'Whisk the dry ingredients together in a large bowl.',
          'Beat in the eggs, milk, and melted butter until smooth.',
          'Pour 1/4 cup rounds onto a hot greased griddle.',
          'Flip when bubbles pop across the surface; cook until golden.',
          'Serve warm with syrup and fruit.',
        ],
      ),
      Recipe(
        id: 'carbonara',
        title: 'Classic Carbonara',
        emoji: '🍝',
        description: 'Roman pasta with eggs, cheese, and crispy pancetta.',
        minutes: 30,
        servings: 2,
        ingredients: [
          '200 g spaghetti',
          '100 g pancetta, diced',
          '2 egg yolks + 1 whole egg',
          '50 g pecorino romano, grated',
          'Freshly cracked black pepper',
        ],
        steps: [
          'Boil the spaghetti in salted water until al dente.',
          'Render the pancetta in a pan until crisp, then kill the heat.',
          'Whisk eggs and cheese with lots of black pepper.',
          'Toss pasta with pancetta off heat, then stir in the egg mix.',
          'Loosen with pasta water and serve immediately.',
        ],
      ),
      Recipe(
        id: 'tacos',
        title: 'Street Tacos',
        emoji: '🌮',
        description: 'Quick charred-meat tacos with lime and cilantro.',
        minutes: 20,
        servings: 3,
        ingredients: [
          '300 g steak or chicken thighs',
          '6 small corn tortillas',
          '1 lime, cut into wedges',
          'Handful of cilantro',
          '1/2 white onion, finely diced',
          'Salsa verde to taste',
        ],
        steps: [
          'Season and sear the meat over high heat; rest and dice.',
          'Char the tortillas directly over the flame or in a dry pan.',
          'Pile meat onto tortillas.',
          'Top with onion, cilantro, salsa, and a squeeze of lime.',
        ],
      ),
      Recipe(
        id: 'curry',
        title: 'Chickpea Coconut Curry',
        emoji: '🍛',
        description: 'A cozy one-pot vegan curry that comes together fast.',
        minutes: 35,
        servings: 4,
        ingredients: [
          '2 cans chickpeas, drained',
          '1 can coconut milk',
          '1 onion, chopped',
          '3 cloves garlic, minced',
          '2 tbsp curry powder',
          '1 can diced tomatoes',
          '2 cups spinach',
        ],
        steps: [
          'Sauté onion and garlic until translucent.',
          'Toast the curry powder for 30 seconds.',
          'Add tomatoes, coconut milk, and chickpeas; simmer 20 minutes.',
          'Stir in spinach until wilted and season to taste.',
          'Serve over rice.',
        ],
      ),
      Recipe(
        id: 'smoothie',
        title: 'Berry Banana Smoothie',
        emoji: '🥤',
        description: 'A five-minute breakfast blender hit.',
        minutes: 5,
        servings: 1,
        ingredients: [
          '1 banana',
          '1 cup frozen mixed berries',
          '1 cup milk of choice',
          '1 tbsp honey',
          '1/2 cup Greek yogurt',
        ],
        steps: [
          'Add everything to a blender.',
          'Blend on high until completely smooth.',
          'Pour and enjoy immediately.',
        ],
      ),
    ];
  }
}
