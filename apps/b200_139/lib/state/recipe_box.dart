import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox() : _recipes = _seedRecipes();

  final List<Recipe> _recipes;
  String _query = '';
  bool _favoritesOnly = false;

  String get query => _query;
  bool get favoritesOnly => _favoritesOnly;
  int get favoriteCount => _recipes.where((r) => r.isFavorite).length;

  List<Recipe> get recipes {
    final q = _query.trim().toLowerCase();
    return _recipes.where((recipe) {
      if (_favoritesOnly && !recipe.isFavorite) {
        return false;
      }
      if (q.isEmpty) {
        return true;
      }
      return recipe.title.toLowerCase().contains(q) ||
          recipe.description.toLowerCase().contains(q) ||
          recipe.tags.any((tag) => tag.toLowerCase().contains(q)) ||
          recipe.ingredients.any((item) => item.toLowerCase().contains(q));
    }).toList(growable: false);
  }

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  void setQuery(String value) {
    if (_query == value) {
      return;
    }
    _query = value;
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    if (_favoritesOnly == value) {
      return;
    }
    _favoritesOnly = value;
    notifyListeners();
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

  Recipe addRecipe({
    required String title,
    required String emoji,
    required String description,
    required List<String> ingredients,
    required List<String> steps,
    required int minutes,
    required int servings,
    List<String> tags = const <String>[],
  }) {
    final recipe = Recipe(
      id: 'recipe-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      emoji: emoji,
      description: description,
      ingredients: ingredients,
      steps: steps,
      minutes: minutes,
      servings: servings,
      tags: tags,
    );
    _recipes.insert(0, recipe);
    notifyListeners();
    return recipe;
  }

  void removeRecipe(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }

  static List<Recipe> _seedRecipes() {
    return const <Recipe>[
      Recipe(
        id: 'lemon-pasta',
        title: 'Creamy Lemon Pasta',
        emoji: '🍝',
        description:
            'A bright, silky weeknight pasta tossed with lemon, parmesan and a little cream.',
        ingredients: <String>[
          '250 g spaghetti',
          '1 lemon (zest and juice)',
          '150 ml heavy cream',
          '60 g parmesan, grated',
          '2 garlic cloves, minced',
          '2 tbsp olive oil',
          'Salt and black pepper',
        ],
        steps: <String>[
          'Boil the spaghetti in salted water until just al dente.',
          'Warm the olive oil and garlic in a wide pan until fragrant.',
          'Stir in the cream and lemon zest, then simmer gently for two minutes.',
          'Toss in the drained pasta with the parmesan and lemon juice.',
          'Season to taste and serve with extra parmesan.',
        ],
        minutes: 25,
        servings: 2,
        tags: <String>['Pasta', 'Vegetarian'],
        isFavorite: true,
      ),
      Recipe(
        id: 'fluffy-pancakes',
        title: 'Fluffy Buttermilk Pancakes',
        emoji: '🥞',
        description:
            'Tall, tender pancakes with crisp edges, perfect for a slow Sunday morning.',
        ingredients: <String>[
          '200 g all-purpose flour',
          '2 tbsp sugar',
          '2 tsp baking powder',
          '1/2 tsp salt',
          '300 ml buttermilk',
          '1 egg',
          '3 tbsp melted butter',
          'Maple syrup, to serve',
        ],
        steps: <String>[
          'Whisk the flour, sugar, baking powder and salt in a bowl.',
          'Beat the buttermilk, egg and melted butter together.',
          'Fold the wet mix into the dry mix until just combined.',
          'Cook ladlefuls on a buttered griddle until bubbles appear, then flip.',
          'Stack high and finish with maple syrup.',
        ],
        minutes: 20,
        servings: 4,
        tags: <String>['Breakfast', 'Sweet'],
      ),
      Recipe(
        id: 'garden-salad',
        title: 'Crunchy Garden Salad',
        emoji: '🥗',
        description:
            'A crisp tangle of greens, cucumber and tomato with a sharp mustard vinaigrette.',
        ingredients: <String>[
          '1 head romaine lettuce',
          '1 cucumber, sliced',
          '200 g cherry tomatoes, halved',
          '1/2 red onion, thinly sliced',
          '2 tbsp olive oil',
          '1 tbsp red wine vinegar',
          '1 tsp Dijon mustard',
          'Salt and pepper',
        ],
        steps: <String>[
          'Wash and dry the lettuce, then tear into bite-sized pieces.',
          'Combine the lettuce, cucumber, tomatoes and onion in a large bowl.',
          'Shake the oil, vinegar, mustard, salt and pepper into a dressing.',
          'Toss just before serving so everything stays crisp.',
        ],
        minutes: 15,
        servings: 3,
        tags: <String>['Salad', 'Vegetarian', 'Quick'],
        isFavorite: true,
      ),
      Recipe(
        id: 'chocolate-cookies',
        title: 'Brown Butter Chocolate Cookies',
        emoji: '🍪',
        description:
            'Chewy centres, crisp rims and pools of dark chocolate in every bite.',
        ingredients: <String>[
          '115 g butter',
          '100 g brown sugar',
          '50 g white sugar',
          '1 egg',
          '1 tsp vanilla extract',
          '150 g flour',
          '1/2 tsp baking soda',
          '150 g dark chocolate, chopped',
          'Flaky sea salt',
        ],
        steps: <String>[
          'Brown the butter in a saucepan until nutty, then cool slightly.',
          'Beat in both sugars, the egg and vanilla until glossy.',
          'Fold in the flour and baking soda, then the chocolate.',
          'Chill the dough for 30 minutes and heat the oven to 180°C.',
          'Bake spoonfuls for 10 to 12 minutes and finish with sea salt.',
        ],
        minutes: 45,
        servings: 12,
        tags: <String>['Dessert', 'Baking'],
      ),
      Recipe(
        id: 'miso-ramen',
        title: 'Weeknight Miso Ramen',
        emoji: '🍜',
        description:
            'A warming bowl of noodles in savoury miso broth with greens and a jammy egg.',
        ingredients: <String>[
          '2 portions ramen noodles',
          '2 tbsp white miso paste',
          '700 ml vegetable stock',
          '1 tbsp soy sauce',
          '1 tsp sesame oil',
          '2 eggs',
          '100 g spinach',
          '2 spring onions, sliced',
        ],
        steps: <String>[
          'Soft-boil the eggs for seven minutes, then cool and peel.',
          'Warm the stock and whisk in the miso, soy sauce and sesame oil.',
          'Cook the noodles according to the package instructions.',
          'Wilt the spinach in the hot broth for a minute.',
          'Assemble the bowls with noodles, broth, egg and spring onions.',
        ],
        minutes: 30,
        servings: 2,
        tags: <String>['Soup', 'Japanese'],
      ),
    ];
  }
}
