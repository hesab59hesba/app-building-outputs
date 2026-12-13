import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore({List<Recipe>? seedRecipes})
      : _recipes = List<Recipe>.of(seedRecipes ?? _seedRecipes);

  final List<Recipe> _recipes;

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);

  List<String> get categories =>
      _recipes.map((recipe) => recipe.category).toSet().toList();

  Recipe? recipeById(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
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
}

const List<Recipe> _seedRecipes = [
  Recipe(
    id: 'shakshuka',
    title: 'Sunrise Shakshuka',
    description:
        'Eggs poached in a smoky tomato and pepper sauce — a one-pan brunch '
        'classic that tastes like a slow morning.',
    emoji: '🍳',
    category: 'Breakfast',
    minutes: 25,
    servings: 2,
    ingredients: [
      '4 eggs',
      '1 can (400 g) crushed tomatoes',
      '1 onion, thinly sliced',
      '1 red bell pepper, sliced',
      '1 tsp ground cumin',
      '1 tsp smoked paprika',
      '80 g feta, crumbled',
      'Handful of fresh parsley',
    ],
    steps: [
      'Soften the onion and pepper in an oiled skillet over medium heat, about 6 minutes.',
      'Stir in the garlic, cumin, and paprika, then pour in the tomatoes and simmer for 8 minutes.',
      'Make four wells in the sauce and crack an egg into each; cover and cook until the whites set.',
      'Crumble feta over the top, scatter parsley, and serve straight from the pan with bread.',
    ],
  ),
  Recipe(
    id: 'avocado-toast',
    title: 'Avocado Toast Deluxe',
    description:
        'Crunchy sourdough piled with lemony smashed avocado, chili crisp, '
        'and a jammy egg on top.',
    emoji: '🥑',
    category: 'Breakfast',
    minutes: 10,
    servings: 1,
    ingredients: [
      '2 slices sourdough bread',
      '1 ripe avocado',
      '1 egg',
      'Juice of half a lemon',
      '1 tsp chili crisp',
      'Flaky salt and black pepper',
    ],
    steps: [
      'Toast the sourdough until deeply golden.',
      'Smash the avocado with lemon juice, salt, and pepper.',
      'Boil the egg for 6½ minutes, then peel it under cold water.',
      'Spread the avocado on the toast, top with the halved egg and chili crisp.',
    ],
  ),
  Recipe(
    id: 'citrus-salad',
    title: 'Citrus Crunch Salad',
    description:
        'A bright winter salad of orange segments, shaved fennel, and toasted '
        'almonds in a honey-mustard dressing.',
    emoji: '🥗',
    category: 'Lunch',
    minutes: 15,
    servings: 2,
    ingredients: [
      '2 oranges',
      '1 bulb fennel, shaved thin',
      '60 g arugula',
      '30 g toasted almonds, roughly chopped',
      '2 tbsp olive oil',
      '1 tbsp honey',
      '1 tsp whole-grain mustard',
    ],
    steps: [
      'Whisk the olive oil, honey, mustard, and a pinch of salt into a dressing.',
      'Segment the oranges over a bowl to catch the juice and add the juice to the dressing.',
      'Toss the arugula and fennel with the dressing until just coated.',
      'Top with orange segments and almonds and serve immediately.',
    ],
  ),
  Recipe(
    id: 'miso-ramen',
    title: 'Midnight Miso Ramen',
    description:
        'A weeknight bowl of springy noodles in a rich miso broth with corn, '
        'scallions, and a soft egg.',
    emoji: '🍜',
    category: 'Dinner',
    minutes: 35,
    servings: 2,
    ingredients: [
      '200 g ramen noodles',
      '3 tbsp white miso paste',
      '3 cups chicken or vegetable stock',
      '2 eggs',
      '1 ear of corn, kernels removed',
      '2 scallions, sliced',
      '1 sheet nori, quartered',
      '1 tsp sesame oil',
    ],
    steps: [
      'Boil the eggs for 6½ minutes, chill in ice water, then peel and halve.',
      'Warm the stock, then whisk in the miso paste off the heat so it stays smooth.',
      'Cook the noodles, drain, and divide between two deep bowls.',
      'Ladle over the broth, then top with corn, scallions, egg, nori, and sesame oil.',
    ],
  ),
  Recipe(
    id: 'street-tacos',
    title: 'Street-Style Tacos',
    description:
        'Charred, chili-lime chicken tucked into warm corn tortillas with '
        'quick-pickled onion and lots of cilantro.',
    emoji: '🌮',
    category: 'Dinner',
    minutes: 30,
    servings: 4,
    ingredients: [
      '500 g chicken thighs',
      '2 tsp chili powder',
      'Juice of 2 limes',
      '12 small corn tortillas',
      '1 red onion, thinly sliced',
      '150 g cherry tomatoes, quartered',
      'Bunch of cilantro, chopped',
      'Queso fresco, to finish',
    ],
    steps: [
      'Toss the chicken with chili powder, half the lime juice, and salt; rest 10 minutes.',
      'Slice the onion thin and cover with the remaining lime juice and a pinch of salt.',
      'Grill or sear the chicken until charred and cooked through, then rest and slice.',
      'Warm the tortillas, fill with chicken, and top with onion, tomatoes, cilantro, and queso fresco.',
    ],
  ),
  Recipe(
    id: 'chocolate-mousse',
    title: 'Velvet Chocolate Mousse',
    description:
        'A two-ingredient-at-heart French mousse: dark chocolate folded with '
        'air, chilled until spoonably silky.',
    emoji: '🍫',
    category: 'Dessert',
    minutes: 40,
    servings: 4,
    ingredients: [
      '200 g dark chocolate (70%)',
      '4 eggs, separated',
      '1 pinch of salt',
      '1 tbsp sugar',
      'Cocoa powder, for dusting',
    ],
    steps: [
      'Melt the chocolate gently over a water bath and let it cool until just warm.',
      'Whisk the yolks into the chocolate one at a time.',
      'Beat the whites with salt and sugar to soft peaks, then fold them into the chocolate in thirds.',
      'Spoon into glasses and chill for at least 4 hours; dust with cocoa before serving.',
    ],
  ),
];
