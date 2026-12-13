import 'package:flutter/foundation.dart';

import 'recipe.dart';

/// In-memory store of recipes with favorite state and list filtering.
class RecipeBox extends ChangeNotifier {
  RecipeBox() : _recipes = List.of(seedRecipes);

  final List<Recipe> _recipes;
  bool showFavoritesOnly = false;

  List<Recipe> get recipes => List.unmodifiable(
        showFavoritesOnly
            ? _recipes.where((r) => r.isFavorite)
            : _recipes,
      );

  int get favoriteCount => _recipes.where((r) => r.isFavorite).length;

  Recipe? byId(String id) {
    final index = _recipes.indexWhere((r) => r.id == id);
    return index == -1 ? null : _recipes[index];
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((r) => r.id == id);
    if (index == -1) return;
    _recipes[index] = _recipes[index].copyWith(
      isFavorite: !_recipes[index].isFavorite,
    );
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    if (showFavoritesOnly == value) return;
    showFavoritesOnly = value;
    notifyListeners();
  }

  static const List<Recipe> seedRecipes = [
    Recipe(
      id: 'pancakes',
      emoji: '🥞',
      title: 'Fluffy Pancakes',
      timeMinutes: 20,
      servings: 2,
      ingredients: [
        '1 cup flour',
        '1 tbsp sugar',
        '1 tsp baking powder',
        '1 egg',
        '3/4 cup milk',
        'Butter, for the pan',
      ],
      steps: [
        'Whisk the dry ingredients together in a bowl.',
        'Add the egg and milk, whisk until just combined.',
        'Cook 1/4-cup portions on medium heat until bubbles form.',
        'Flip and cook one more minute, then serve with syrup.',
      ],
    ),
    Recipe(
      id: 'aglio-olio',
      emoji: '🍝',
      title: 'Spaghetti Aglio e Olio',
      timeMinutes: 25,
      servings: 2,
      ingredients: [
        '200 g spaghetti',
        '4 cloves garlic, thinly sliced',
        '1/3 cup olive oil',
        'Pinch of red pepper flakes',
        'Chopped parsley',
        'Grated parmesan',
      ],
      steps: [
        'Boil the spaghetti in salted water until al dente.',
        'Gently warm the garlic and pepper flakes in olive oil.',
        'Toss the drained pasta in the oil with a splash of pasta water.',
        'Finish with parsley and parmesan.',
      ],
    ),
    Recipe(
      id: 'greek-salad',
      emoji: '🥗',
      title: 'Greek Salad',
      timeMinutes: 15,
      servings: 4,
      ingredients: [
        '3 tomatoes, chunked',
        '1 cucumber, sliced',
        '1/2 red onion, thinly sliced',
        'Kalamata olives',
        'Block of feta',
        'Olive oil and dried oregano',
      ],
      steps: [
        'Combine the tomatoes, cucumber, onion, and olives in a bowl.',
        'Lay the feta on top and sprinkle with oregano.',
        'Dress with olive oil and toss lightly before serving.',
      ],
    ),
    Recipe(
      id: 'chickpea-curry',
      emoji: '🍛',
      title: 'Chickpea Curry',
      timeMinutes: 35,
      servings: 4,
      ingredients: [
        '2 cans chickpeas, drained',
        '1 onion, diced',
        '2 tbsp curry powder',
        '1 can coconut milk',
        '2 cups spinach',
        'Rice, to serve',
      ],
      steps: [
        'Soften the onion, then toast the curry powder for a minute.',
        'Add chickpeas and coconut milk; simmer 15 minutes.',
        'Stir in spinach until wilted and season to taste.',
        'Serve over steamed rice.',
      ],
    ),
    Recipe(
      id: 'bean-tacos',
      emoji: '🌮',
      title: 'Black Bean Tacos',
      timeMinutes: 20,
      servings: 3,
      ingredients: [
        '1 can black beans',
        '1 tsp cumin',
        '1 tsp smoked paprika',
        'Corn tortillas',
        'Avocado and lime',
        'Cilantro',
      ],
      steps: [
        'Warm the beans with cumin and paprika, mashing lightly.',
        'Char the tortillas briefly over a hot pan.',
        'Fill with beans, avocado, lime, and cilantro.',
      ],
    ),
    Recipe(
      id: 'mug-cake',
      emoji: '🍫',
      title: 'Chocolate Mug Cake',
      timeMinutes: 10,
      servings: 1,
      ingredients: [
        '4 tbsp flour',
        '4 tbsp sugar',
        '2 tbsp cocoa powder',
        '3 tbsp milk',
        '2 tbsp oil',
        'Chocolate chips',
      ],
      steps: [
        'Stir the dry ingredients together in a large mug.',
        'Mix in milk and oil until smooth.',
        'Top with chocolate chips.',
        'Microwave 70-90 seconds and eat warm.',
      ],
    ),
  ];
}
