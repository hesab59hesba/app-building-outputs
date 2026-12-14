import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() {
    _favorites.add('pasta');
    _favorites.add('oats');
  }

  final List<Recipe> _recipes = const [
    Recipe(
      id: 'pasta',
      title: 'Creamy Tomato Pasta',
      emoji: '🍝',
      description:
          'A silky tomato sauce rounded out with cream and parmesan. Weeknight comfort in one pan.',
      category: 'Italian',
      minutes: 25,
      servings: 2,
      ingredients: [
        '200 g spaghetti',
        '2 tbsp olive oil',
        '3 garlic cloves, minced',
        '400 g crushed tomatoes',
        '80 ml heavy cream',
        '40 g parmesan, grated',
        '1 tsp dried oregano',
        'Salt and black pepper',
        'Fresh basil, to finish',
      ],
      steps: [
        'Boil the spaghetti in well-salted water until just shy of al dente.',
        'Warm the olive oil and gently fry the garlic until fragrant, about 1 minute.',
        'Add the crushed tomatoes, oregano, salt, and pepper. Simmer for 10 minutes.',
        'Stir in the cream and parmesan, then toss the drained pasta through the sauce.',
        'Loosen with a splash of pasta water and finish with basil.',
      ],
    ),
    Recipe(
      id: 'chickpea',
      title: 'Smoky Chickpea Bowl',
      emoji: '🥙',
      description:
          'Crispy spiced chickpeas, bright greens, and a lemon tahini drizzle over warm rice.',
      category: 'Vegan',
      minutes: 20,
      servings: 2,
      ingredients: [
        '1 can chickpeas, drained',
        '1 tbsp olive oil',
        '1 tsp smoked paprika',
        '1 tsp ground cumin',
        '160 g cooked rice',
        '1 handful baby spinach',
        '1 tomato, diced',
        '2 tbsp tahini',
        'Juice of 1 lemon',
        'Pinch of salt',
      ],
      steps: [
        'Pat the chickpeas dry and toss with oil, paprika, cumin, and salt.',
        'Roast at 220°C for 15 minutes until crisp at the edges.',
        'Whisk the tahini with lemon juice and a little water until pourable.',
        'Build bowls with rice, spinach, tomato, and the hot chickpeas.',
        'Drizzle with tahini sauce and serve immediately.',
      ],
    ),
    Recipe(
      id: 'chicken',
      title: 'Lemon Herb Chicken',
      emoji: '🍗',
      description:
          'Golden pan-seared chicken with a glossy lemon and herb pan sauce. Simple but special.',
      category: 'Dinner',
      minutes: 35,
      servings: 4,
      ingredients: [
        '4 boneless chicken thighs',
        '2 tbsp olive oil',
        '1 lemon, zested and juiced',
        '2 garlic cloves, crushed',
        '1 tsp chopped thyme',
        '1 tsp chopped rosemary',
        '120 ml chicken stock',
        '20 g butter',
        'Salt and black pepper',
      ],
      steps: [
        'Season the chicken generously with salt and pepper.',
        'Sear skin-side down in olive oil for 6 minutes, then flip and cook through.',
        'Set the chicken aside and soften the garlic in the same pan.',
        'Add stock, lemon juice, zest, and herbs. Reduce by half.',
        'Swirl in the butter, return the chicken, and spoon the sauce over the top.',
      ],
    ),
    Recipe(
      id: 'oats',
      title: 'Berry Overnight Oats',
      emoji: '🥣',
      description:
          'Creamy make-ahead oats layered with yogurt and macerated berries. Five minutes tonight, breakfast solved.',
      category: 'Breakfast',
      minutes: 8,
      servings: 2,
      ingredients: [
        '100 g rolled oats',
        '250 ml milk',
        '120 g Greek yogurt',
        '1 tbsp maple syrup',
        '1 tsp vanilla extract',
        '150 g mixed berries',
        '1 tsp chia seeds',
        'Pinch of salt',
      ],
      steps: [
        'Stir the oats, milk, yogurt, maple syrup, vanilla, chia, and salt together.',
        'Divide between two jars and refrigerate overnight.',
        'Crush half the berries with a fork and fold through the remaining fruit.',
        'Top the oats with berries just before eating.',
      ],
    ),
    Recipe(
      id: 'soup',
      title: 'Roasted Veggie Soup',
      emoji: '🥕',
      description:
          'Caramelized root vegetables blended into a velvety soup with a hint of ginger.',
      category: 'Soup',
      minutes: 40,
      servings: 4,
      ingredients: [
        '3 carrots, chopped',
        '1 sweet potato, cubed',
        '1 onion, quartered',
        '2 tbsp olive oil',
        '1 tsp grated ginger',
        '700 ml vegetable stock',
        '100 ml coconut milk',
        'Salt and black pepper',
        'Toasted pumpkin seeds',
      ],
      steps: [
        'Toss the carrots, sweet potato, and onion with oil, salt, and pepper.',
        'Roast at 200°C for 25 minutes until tender and browned.',
        'Transfer the vegetables to a pot with ginger and stock.',
        'Simmer for 10 minutes, then blend until smooth.',
        'Stir in the coconut milk, adjust seasoning, and top with pumpkin seeds.',
      ],
    ),
    Recipe(
      id: 'cake',
      title: 'Dark Chocolate Mug Cake',
      emoji: '🍫',
      description:
          'A fudgy single-serving cake that cooks in the microwave in under two minutes.',
      category: 'Dessert',
      minutes: 7,
      servings: 1,
      ingredients: [
        '4 tbsp all-purpose flour',
        '2 tbsp cocoa powder',
        '2 tbsp sugar',
        '1/4 tsp baking powder',
        '3 tbsp milk',
        '2 tbsp neutral oil',
        '1 tbsp chocolate chips',
        'Pinch of salt',
      ],
      steps: [
        'Whisk the dry ingredients together in a large microwave-safe mug.',
        'Stir in the milk and oil until just combined, then fold in the chocolate chips.',
        'Microwave on high for 60–90 seconds, until risen and set at the edges.',
        'Rest for 1 minute before eating — the center should stay fudgy.',
      ],
    ),
  ];

  final Set<String> _favorites = <String>{};
  String _query = '';
  bool _favoritesOnly = false;

  String get query => _query;
  bool get favoritesOnly => _favoritesOnly;
  int get favoriteCount => _favorites.length;

  List<Recipe> get recipes {
    final term = _query.trim().toLowerCase();
    return _recipes.where((recipe) {
      final matchesQuery = term.isEmpty ||
          recipe.title.toLowerCase().contains(term) ||
          recipe.category.toLowerCase().contains(term) ||
          recipe.ingredients.any((item) => item.toLowerCase().contains(term));
      final matchesFavorite = !_favoritesOnly || _favorites.contains(recipe.id);
      return matchesQuery && matchesFavorite;
    }).toList(growable: false);
  }

  bool isFavorite(String id) => _favorites.contains(id);

  void toggleFavorite(String id) {
    if (!_favorites.remove(id)) {
      _favorites.add(id);
    }
    notifyListeners();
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
}
