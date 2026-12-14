import 'package:flutter/foundation.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.emoji,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String emoji;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
}

class RecipeStore extends ChangeNotifier {
  RecipeStore();

  static const List<String> _baseCategories = <String>[
    'Breakfast',
    'Lunch',
    'Dinner',
    'Dessert',
  ];

  final List<Recipe> _recipes = <Recipe>[
    const Recipe(
      id: 'avocado-toast',
      title: 'Avocado Toast',
      description: 'Crispy sourdough, smashed avocado and a jammy egg.',
      category: 'Breakfast',
      emoji: '🥑',
      minutes: 10,
      servings: 1,
      ingredients: <String>[
        '2 slices sourdough bread',
        '1 ripe avocado',
        '1 egg',
        '1 tsp lemon juice',
        'Chili flakes, salt and pepper',
      ],
      steps: <String>[
        'Toast the bread until golden and crisp.',
        'Mash the avocado with lemon juice, salt and pepper.',
        'Soft-boil the egg for 6 minutes, then peel and halve it.',
        'Spread avocado on toast, top with the egg and chili flakes.',
      ],
    ),
    const Recipe(
      id: 'berry-pancakes',
      title: 'Berry Pancakes',
      description: 'Fluffy pancakes stacked high with fresh berries and syrup.',
      category: 'Breakfast',
      emoji: '🥞',
      minutes: 25,
      servings: 3,
      ingredients: <String>[
        '1 1/2 cups flour',
        '2 tbsp sugar',
        '1 tbsp baking powder',
        '1 1/4 cups milk',
        '1 egg',
        '1 cup mixed berries',
        'Maple syrup',
      ],
      steps: <String>[
        'Whisk the flour, sugar and baking powder together.',
        'Beat in the milk and egg until the batter is smooth.',
        'Cook ladles of batter on a hot buttered pan for 2 minutes per side.',
        'Stack the pancakes, add berries and drizzle with syrup.',
      ],
    ),
    const Recipe(
      id: 'rainbow-salad',
      title: 'Rainbow Crunch Salad',
      description: 'A colorful bowl of crunchy vegetables with lemon dressing.',
      category: 'Lunch',
      emoji: '🥗',
      minutes: 15,
      servings: 2,
      ingredients: <String>[
        '2 cups mixed lettuce',
        '1 carrot, grated',
        '1/2 red cabbage, shredded',
        '1 bell pepper, sliced',
        '1 tbsp olive oil',
        '1 tbsp lemon juice',
        'Toasted seeds',
      ],
      steps: <String>[
        'Wash and chop all the vegetables.',
        'Toss the vegetables together in a large bowl.',
        'Whisk the olive oil and lemon juice into a dressing.',
        'Drizzle over the salad and finish with toasted seeds.',
      ],
    ),
    const Recipe(
      id: 'tomato-pasta',
      title: 'Weeknight Tomato Pasta',
      description: 'Silky tomato sauce with garlic, basil and a little cream.',
      category: 'Dinner',
      emoji: '🍝',
      minutes: 30,
      servings: 4,
      ingredients: <String>[
        '400 g spaghetti',
        '2 tbsp olive oil',
        '3 cloves garlic, sliced',
        '1 can crushed tomatoes',
        '1/4 cup cream',
        'Handful of fresh basil',
        'Parmesan to serve',
      ],
      steps: <String>[
        'Boil the spaghetti in salted water until al dente.',
        'Soften the garlic in olive oil, then add the tomatoes.',
        'Simmer the sauce for 15 minutes and stir in the cream.',
        'Toss the pasta with the sauce and top with basil and parmesan.',
      ],
    ),
    const Recipe(
      id: 'lemon-chicken',
      title: 'Lemon Herb Chicken',
      description: 'Pan-seared chicken with garlic, lemon and rosemary.',
      category: 'Dinner',
      emoji: '🍗',
      minutes: 35,
      servings: 2,
      ingredients: <String>[
        '2 chicken breasts',
        '2 tbsp olive oil',
        '2 cloves garlic, minced',
        '1 lemon, juiced and zested',
        '1 sprig rosemary',
        'Salt and pepper',
      ],
      steps: <String>[
        'Season the chicken generously with salt and pepper.',
        'Sear in olive oil for 6 minutes per side until golden.',
        'Add garlic, lemon juice, zest and rosemary to the pan.',
        'Spoon the pan sauce over the chicken and rest for 5 minutes.',
      ],
    ),
    const Recipe(
      id: 'chocolate-mug-cake',
      title: 'Chocolate Mug Cake',
      description: 'A warm single-serving chocolate cake in five minutes.',
      category: 'Dessert',
      emoji: '🍫',
      minutes: 5,
      servings: 1,
      ingredients: <String>[
        '4 tbsp flour',
        '2 tbsp cocoa powder',
        '3 tbsp sugar',
        '3 tbsp milk',
        '2 tbsp melted butter',
        '1/4 tsp baking powder',
        'Chocolate chips',
      ],
      steps: <String>[
        'Mix the dry ingredients in a large microwave-safe mug.',
        'Stir in the milk and melted butter until smooth.',
        'Drop in the chocolate chips.',
        'Microwave for 60–90 seconds and let cool slightly before eating.',
      ],
    ),
  ];

  final Set<String> _favoriteIds = <String>{'berry-pancakes'};

  String _query = '';
  String _selectedCategory = 'All';

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);

  List<String> get categories =>
      <String>['All', ..._baseCategories];

  String get query => _query;

  String get selectedCategory => _selectedCategory;

  int get favoriteCount => _favoriteIds.length;

  List<Recipe> get visibleRecipes {
    final String q = _query.trim().toLowerCase();
    return _recipes.where((Recipe recipe) {
      final bool matchesCategory = _selectedCategory == 'All' ||
          recipe.category == _selectedCategory;
      final bool matchesQuery = q.isEmpty ||
          recipe.title.toLowerCase().contains(q) ||
          recipe.description.toLowerCase().contains(q) ||
          recipe.category.toLowerCase().contains(q) ||
          recipe.ingredients
              .any((String item) => item.toLowerCase().contains(q));
      return matchesCategory && matchesQuery;
    }).toList();
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

  Recipe? byId(String id) {
    for (final Recipe recipe in _recipes) {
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

  void setCategory(String category) {
    if (_selectedCategory == category) {
      return;
    }
    _selectedCategory = category;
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
}
