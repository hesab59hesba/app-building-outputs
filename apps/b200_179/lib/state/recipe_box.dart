import 'package:flutter/foundation.dart';

import '../data/sample_recipes.dart';
import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe>? seed})
      : _recipes = List<Recipe>.of(seed ?? sampleRecipes);

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = <String>{};
  String _query = '';
  bool _favoritesOnly = false;

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);

  String get query => _query;

  bool get favoritesOnly => _favoritesOnly;

  int get favoriteCount => _favoriteIds.length;

  List<Recipe> get visibleRecipes {
    final needle = _query.trim().toLowerCase();
    return _recipes.where((recipe) {
      final matchesFavorite =
          !_favoritesOnly || _favoriteIds.contains(recipe.id);
      if (!matchesFavorite) {
        return false;
      }
      if (needle.isEmpty) {
        return true;
      }
      return recipe.title.toLowerCase().contains(needle) ||
          recipe.category.toLowerCase().contains(needle) ||
          recipe.description.toLowerCase().contains(needle) ||
          recipe.ingredients
              .any((item) => item.toLowerCase().contains(needle));
    }).toList();
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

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
}
