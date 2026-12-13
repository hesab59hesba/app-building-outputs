import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox() {
    _recipes.addAll([
      const Recipe(
        id: 'r1',
        title: 'Garlic Butter Pasta',
        description: 'A 20-minute weeknight pasta with a silky garlic sauce.',
        emoji: '🍝',
        ingredients: [
          '200 g spaghetti',
          '3 cloves garlic',
          '60 g butter',
          '30 g grated parmesan',
          'Salt and black pepper',
        ],
        steps: [
          'Boil the pasta in well-salted water until al dente.',
          'Melt the butter with sliced garlic over low heat until fragrant.',
          'Toss the pasta with the garlic butter and a splash of pasta water.',
          'Finish with parmesan, salt, and pepper.',
        ],
      ),
      const Recipe(
        id: 'r2',
        title: 'Shakshuka',
        description: 'Eggs poached in a spiced tomato and pepper stew.',
        emoji: '🍳',
        ingredients: [
          '4 eggs',
          '400 g canned tomatoes',
          '1 red bell pepper',
          '1 onion',
          '2 tsp smoked paprika',
          'Olive oil',
        ],
        steps: [
          'Soften the onion and pepper in olive oil.',
          'Add paprika and tomatoes, then simmer for 10 minutes.',
          'Crack the eggs into wells in the sauce.',
          'Cover and cook until the whites are just set.',
        ],
      ),
      const Recipe(
        id: 'r3',
        title: 'Caprese Salad',
        description: 'A three-ingredient summer classic: tomato, mozzarella, basil.',
        emoji: '🥗',
        ingredients: [
          '3 ripe tomatoes',
          '200 g fresh mozzarella',
          'A handful of basil leaves',
          'Extra virgin olive oil',
          'Flaky salt',
        ],
        steps: [
          'Slice the tomatoes and mozzarella into thick rounds.',
          'Layer them on a plate with basil leaves between slices.',
          'Drizzle with olive oil and finish with flaky salt.',
        ],
      ),
      const Recipe(
        id: 'r4',
        title: 'Miso Soup',
        description: 'A comforting 15-minute Japanese staple.',
        emoji: '🍲',
        ingredients: [
          '3 cups dashi stock',
          '2 tbsp white miso paste',
          '100 g silken tofu, cubed',
          '2 tbsp dried wakame',
          '1 spring onion, sliced',
        ],
        steps: [
          'Warm the dashi stock without boiling it.',
          'Whisk in the miso paste until dissolved.',
          'Add the tofu and wakame, then heat gently.',
          'Serve topped with sliced spring onion.',
        ],
      ),
    ]);
  }

  final List<Recipe> _recipes = [];
  String _query = '';

  List<Recipe> get recipes {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) {
      return List.unmodifiable(_recipes);
    }
    return List.unmodifiable(
      _recipes.where(
        (r) =>
            r.title.toLowerCase().contains(q) ||
            r.description.toLowerCase().contains(q),
      ),
    );
  }

  String get query => _query;

  int get favoriteCount => _recipes.where((r) => r.isFavorite).length;

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  void setQuery(String query) {
    _query = query;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((r) => r.id == id);
    if (index == -1) {
      return;
    }
    _recipes[index] = _recipes[index].copyWith(isFavorite: !_recipes[index].isFavorite);
    notifyListeners();
  }

  void addRecipe({
    required String title,
    required String description,
    required String emoji,
    required List<String> ingredients,
    required List<String> steps,
  }) {
    _recipes.add(
      Recipe(
        id: 'r${DateTime.now().microsecondsSinceEpoch}',
        title: title.trim(),
        description: description.trim(),
        emoji: emoji.trim().isEmpty ? '🍲' : emoji.trim(),
        ingredients: ingredients,
        steps: steps,
      ),
    );
    _query = '';
    notifyListeners();
  }
}
