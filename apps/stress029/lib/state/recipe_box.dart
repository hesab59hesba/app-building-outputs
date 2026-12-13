import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

/// In-memory store of recipes. Notifies listeners on every mutation.
class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe>? seed}) : _recipes = List.of(seed ?? _seedRecipes());

  final List<Recipe> _recipes;
  int _idCounter = 0;

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  List<String> get categories =>
      (_recipes.map((r) => r.category).toSet().toList())..sort();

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

  void addRecipe({
    required String title,
    required String emoji,
    required String category,
    required int minutes,
    required List<String> ingredients,
    required List<String> steps,
  }) {
    _recipes.add(Recipe(
      id: 'custom-${_idCounter++}',
      title: title,
      emoji: emoji,
      category: category,
      minutes: minutes,
      ingredients: ingredients,
      steps: steps,
    ));
    notifyListeners();
  }

  void deleteRecipe(String id) {
    _recipes.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  static List<Recipe> _seedRecipes() {
    return const [
      Recipe(
        id: 'r1',
        title: 'Fluffy Buttermilk Pancakes',
        emoji: '🥞',
        category: 'Breakfast',
        minutes: 20,
        ingredients: [
          '1 1/2 cups all-purpose flour',
          '2 tbsp sugar',
          '2 tsp baking powder',
          '1/2 tsp salt',
          '1 3/4 cups buttermilk',
          '2 large eggs',
          '2 tbsp melted butter',
        ],
        steps: [
          'Whisk the flour, sugar, baking powder and salt together in a large bowl.',
          'In a second bowl, beat the buttermilk, eggs and melted butter.',
          'Fold the wet mixture into the dry ingredients until just combined; a few lumps are fine.',
          'Cook 1/4-cup portions on a buttered griddle over medium heat until bubbles pop, about 2 minutes.',
          'Flip and cook 1 more minute until golden. Serve warm with syrup.',
        ],
      ),
      Recipe(
        id: 'r2',
        title: 'Spicy Tomato Pasta',
        emoji: '🍝',
        category: 'Dinner',
        minutes: 30,
        ingredients: [
          '12 oz spaghetti',
          '1 can (28 oz) crushed tomatoes',
          '3 cloves garlic, sliced',
          '1 tsp chili flakes',
          '3 tbsp olive oil',
          'Fresh basil leaves',
          'Grated parmesan',
        ],
        steps: [
          'Boil the spaghetti in salted water until al dente. Reserve a cup of pasta water.',
          'Warm the olive oil with garlic and chili flakes until fragrant.',
          'Add the crushed tomatoes, season with salt and simmer 10 minutes.',
          'Toss the pasta in the sauce with a splash of pasta water.',
          'Finish with torn basil and parmesan.',
        ],
      ),
      Recipe(
        id: 'r3',
        title: 'Avocado Toast Deluxe',
        emoji: '🥑',
        category: 'Breakfast',
        minutes: 10,
        ingredients: [
          '2 slices sourdough bread',
          '1 ripe avocado',
          '2 eggs',
          '1 tsp lemon juice',
          'Chili flakes',
          'Flaky salt',
        ],
        steps: [
          'Toast the sourdough until deeply golden.',
          'Mash the avocado with lemon juice and a pinch of salt.',
          'Fry or poach the eggs to your liking.',
          'Spread the avocado on toast, top with eggs, chili flakes and flaky salt.',
        ],
      ),
      Recipe(
        id: 'r4',
        title: 'Honey Garlic Salmon',
        emoji: '🍯',
        category: 'Dinner',
        minutes: 25,
        ingredients: [
          '2 salmon fillets',
          '3 tbsp honey',
          '3 tbsp soy sauce',
          '4 cloves garlic, minced',
          '1 tbsp butter',
          'Lemon wedges',
        ],
        steps: [
          'Pat the salmon dry and season with salt and pepper.',
          'Sear skin-side down in butter over medium-high heat for 4 minutes.',
          'Flip, add garlic, and cook 3 more minutes.',
          'Stir in honey and soy sauce; spoon the glaze over the salmon until sticky.',
          'Rest 2 minutes and serve with lemon wedges.',
        ],
      ),
      Recipe(
        id: 'r5',
        title: 'Chewy Chocolate Chip Cookies',
        emoji: '🍪',
        category: 'Dessert',
        minutes: 35,
        ingredients: [
          '2 1/4 cups flour',
          '1 tsp baking soda',
          '1 cup softened butter',
          '3/4 cup brown sugar',
          '1/2 cup white sugar',
          '2 eggs',
          '2 cups chocolate chips',
        ],
        steps: [
          'Cream the butter with both sugars until light and fluffy.',
          'Beat in the eggs one at a time, then the vanilla.',
          'Mix in flour and baking soda, then fold in the chocolate chips.',
          'Scoop onto lined trays and chill 20 minutes.',
          'Bake at 350°F for 11-12 minutes until edges set and centers look soft.',
        ],
      ),
      Recipe(
        id: 'r6',
        title: 'Lemon Herb Chickpea Salad',
        emoji: '🥗',
        category: 'Lunch',
        minutes: 15,
        ingredients: [
          '2 cans chickpeas, drained',
          '1 cucumber, diced',
          '1 cup cherry tomatoes, halved',
          '1/4 red onion, thinly sliced',
          'Juice of 1 lemon',
          '3 tbsp olive oil',
          'Handful of parsley, chopped',
        ],
        steps: [
          'Rinse and drain the chickpeas well.',
          'Whisk the lemon juice with olive oil, salt and pepper.',
          'Toss everything together in a large bowl.',
          'Let sit 10 minutes so the flavors mingle, then serve.',
        ],
      ),
    ];
  }
}
