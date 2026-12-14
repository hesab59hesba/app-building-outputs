import 'package:flutter/material.dart';

import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe>? recipes})
    : _recipes = List<Recipe>.of(recipes ?? const <Recipe>[]);

  factory RecipeBox.seeded() => RecipeBox(recipes: _seedRecipes);

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = <String>{};
  String _query = '';
  bool _favoritesOnly = false;

  List<Recipe> get all => List<Recipe>.unmodifiable(_recipes);

  String get query => _query;

  bool get favoritesOnly => _favoritesOnly;

  int get favoriteCount => _favoriteIds.length;

  List<Recipe> get visibleRecipes {
    return _recipes.where((recipe) {
      if (_favoritesOnly && !isFavorite(recipe.id)) {
        return false;
      }
      return recipe.matches(_query);
    }).toList(growable: false);
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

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
    if (!_favoriteIds.remove(id)) {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  static const List<Recipe> _seedRecipes = <Recipe>[
    Recipe(
      id: 'creamy-tomato-pasta',
      name: 'Creamy Tomato Pasta',
      emoji: '🍝',
      description:
          'Silky tomato sauce with garlic, cream and a shower of parmesan. '
          'A weeknight favorite that tastes like a slow Sunday.',
      minutes: 25,
      servings: 2,
      tags: <String>['Italian', 'Vegetarian', 'Quick'],
      ingredients: <String>[
        '250 g spaghetti',
        '2 tbsp olive oil',
        '2 cloves garlic, minced',
        '400 g crushed tomatoes',
        '100 ml heavy cream',
        '40 g parmesan, grated',
        'Handful of fresh basil',
        'Salt and black pepper',
      ],
      steps: <String>[
        'Boil the spaghetti in salted water until just al dente.',
        'Warm the olive oil and gently fry the garlic until fragrant.',
        'Add the tomatoes and simmer for 8 minutes.',
        'Stir in the cream and parmesan, then season to taste.',
        'Toss the pasta with the sauce and finish with basil.',
      ],
    ),
    Recipe(
      id: 'fluffy-banana-pancakes',
      name: 'Fluffy Banana Pancakes',
      emoji: '🥞',
      description:
          'Light, golden pancakes sweetened with ripe bananas. '
          'Perfect for lazy weekend mornings and sleepy breakfasts.',
      minutes: 20,
      servings: 3,
      tags: <String>['Breakfast', 'Sweet'],
      ingredients: <String>[
        '2 ripe bananas',
        '2 eggs',
        '180 ml milk',
        '150 g flour',
        '1 tsp baking powder',
        '1 tbsp sugar',
        'Pinch of salt',
        'Butter for the pan',
      ],
      steps: <String>[
        'Mash the bananas until smooth.',
        'Whisk in the eggs and milk.',
        'Fold in the flour, baking powder, sugar and salt.',
        'Cook small ladles of batter in a buttered pan until golden.',
        'Stack high and serve with maple syrup.',
      ],
    ),
    Recipe(
      id: 'crispy-chickpea-salad',
      name: 'Crispy Chickpea Salad',
      emoji: '🥗',
      description:
          'Crunchy vegetables, herby yogurt and pan-crisped chickpeas. '
          'A bright lunch that keeps you full all afternoon.',
      minutes: 15,
      servings: 2,
      tags: <String>['Healthy', 'Vegetarian', 'Quick'],
      ingredients: <String>[
        '1 can chickpeas, drained',
        '1 cucumber, diced',
        '2 tomatoes, chopped',
        'Half a red onion, sliced',
        '150 g Greek yogurt',
        '1 lemon',
        '2 tbsp olive oil',
        'Fresh parsley and mint',
      ],
      steps: <String>[
        'Dry the chickpeas, then fry them in olive oil until crisp.',
        'Toss the cucumber, tomatoes and onion with lemon juice.',
        'Season the yogurt with salt and a little lemon zest.',
        'Spoon the chickpeas over the vegetables.',
        'Drizzle with yogurt and scatter with fresh herbs.',
      ],
    ),
    Recipe(
      id: 'coconut-chickpea-curry',
      name: 'Coconut Chickpea Curry',
      emoji: '🍛',
      description:
          'A warm, gently spiced curry with coconut milk and tender chickpeas. '
          'One pot, plenty of sauce and rice on the side.',
      minutes: 35,
      servings: 4,
      tags: <String>['Indian', 'Vegan', 'Dinner'],
      ingredients: <String>[
        '2 tbsp coconut oil',
        '1 onion, finely chopped',
        '3 cloves garlic, minced',
        '1 tbsp curry powder',
        '400 g crushed tomatoes',
        '400 ml coconut milk',
        '2 cans chickpeas, drained',
        '150 g spinach',
        'Steamed rice to serve',
      ],
      steps: <String>[
        'Soften the onion in coconut oil for 5 minutes.',
        'Add the garlic and curry powder and toast for 1 minute.',
        'Pour in the tomatoes and coconut milk and bring to a simmer.',
        'Add the chickpeas and cook for 20 minutes.',
        'Stir in the spinach until wilted and serve with rice.',
      ],
    ),
    Recipe(
      id: 'roasted-pumpkin-soup',
      name: 'Roasted Pumpkin Soup',
      emoji: '🎃',
      description:
          'Velvety roasted pumpkin blended with warm spices and a swirl of cream. '
          'Autumn in a bowl, any time of year.',
      minutes: 45,
      servings: 4,
      tags: <String>['Autumn', 'Comfort'],
      ingredients: <String>[
        '1 kg pumpkin, cubed',
        '1 onion, quartered',
        '3 cloves garlic',
        '2 tbsp olive oil',
        '1 tsp ground cumin',
        '750 ml vegetable stock',
        '100 ml cream',
        'Toasted pumpkin seeds',
      ],
      steps: <String>[
        'Heat the oven to 200°C and roast the pumpkin, onion and garlic.',
        'Roast for 25 minutes until caramelized at the edges.',
        'Blend the vegetables with the cumin and vegetable stock.',
        'Simmer gently, then stir in the cream.',
        'Serve topped with toasted pumpkin seeds.',
      ],
    ),
    Recipe(
      id: 'dark-chocolate-cookies',
      name: 'Dark Chocolate Cookies',
      emoji: '🍪',
      description:
          'Chewy centers, crisp edges and pools of dark chocolate. '
          'The kind of cookie that disappears before it cools.',
      minutes: 30,
      servings: 12,
      tags: <String>['Baking', 'Sweet'],
      ingredients: <String>[
        '120 g butter, softened',
        '100 g brown sugar',
        '1 egg',
        '1 tsp vanilla extract',
        '180 g flour',
        '1 tsp baking soda',
        '150 g dark chocolate, chopped',
        'Flaky sea salt',
      ],
      steps: <String>[
        'Cream the butter and brown sugar until fluffy.',
        'Beat in the egg and vanilla.',
        'Fold in the flour, baking soda and chocolate.',
        'Chill the dough for 15 minutes, then scoop onto a tray.',
        'Bake at 180°C for 10 minutes and sprinkle with sea salt.',
      ],
    ),
  ];
}

class RecipeScope extends InheritedNotifier<RecipeBox> {
  const RecipeScope({
    super.key,
    required RecipeBox box,
    required super.child,
  }) : super(notifier: box);

  static RecipeBox of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<RecipeScope>();
    assert(scope != null, 'No RecipeScope found in context');
    return scope!.notifier!;
  }
}
