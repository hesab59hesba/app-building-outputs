import 'package:flutter/foundation.dart';

import '../data/seed_recipes.dart';
import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe>? recipes})
    : _recipes = List<Recipe>.from(recipes ?? const <Recipe>[]);

  RecipeBox.seeded() : _recipes = seedRecipes();

  final List<Recipe> _recipes;
  String _query = '';
  String? _category;
  bool _favoritesOnly = false;

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);
  String get query => _query;
  String? get category => _category;
  bool get favoritesOnly => _favoritesOnly;
  int get favoriteCount => _recipes.where((recipe) => recipe.favorite).length;

  bool get hasActiveFilters =>
      _query.trim().isNotEmpty || _category != null || _favoritesOnly;

  List<String> get categories {
    final seen = <String>{};
    for (final recipe in _recipes) {
      seen.add(recipe.category);
    }
    return seen.toList()..sort();
  }

  List<Recipe> get visibleRecipes {
    final needle = _query.trim().toLowerCase();
    return _recipes.where((recipe) {
      final matchesQuery =
          needle.isEmpty ||
          recipe.title.toLowerCase().contains(needle) ||
          recipe.description.toLowerCase().contains(needle) ||
          recipe.category.toLowerCase().contains(needle) ||
          recipe.ingredients.any((item) => item.toLowerCase().contains(needle));
      final matchesCategory = _category == null || recipe.category == _category;
      final matchesFavorite = !_favoritesOnly || recipe.favorite;
      return matchesQuery && matchesCategory && matchesFavorite;
    }).toList();
  }

  Recipe? findById(String id) {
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

  void setCategory(String? value) {
    if (_category == value) {
      return;
    }
    _category = value;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _category = null;
    _favoritesOnly = false;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    for (var index = 0; index < _recipes.length; index++) {
      final recipe = _recipes[index];
      if (recipe.id == id) {
        _recipes[index] = recipe.copyWith(favorite: !recipe.favorite);
        notifyListeners();
        return;
      }
    }
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void removeRecipe(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }
}
