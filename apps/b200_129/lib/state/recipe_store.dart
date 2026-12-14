import 'package:flutter/foundation.dart';

import '../data/sample_recipes.dart';
import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore({List<Recipe>? initial})
      : _recipes = List<Recipe>.of(initial ?? sampleRecipes);

  final List<Recipe> _recipes;
  String _query = '';
  String _category = 'All';

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);
  String get query => _query;
  String get category => _category;

  List<String> get categories {
    final seen = <String>{'All'};
    for (final recipe in _recipes) {
      seen.add(recipe.category);
    }
    return seen.toList();
  }

  List<Recipe> get filteredRecipes {
    final q = _query.trim().toLowerCase();
    return _recipes.where((recipe) {
      final matchesCategory =
          _category == 'All' || recipe.category == _category;
      final matchesQuery = q.isEmpty ||
          recipe.title.toLowerCase().contains(q) ||
          recipe.category.toLowerCase().contains(q) ||
          recipe.ingredients.any((item) => item.toLowerCase().contains(q));
      return matchesCategory && matchesQuery;
    }).toList();
  }

  int get favoriteCount =>
      _recipes.where((recipe) => recipe.favorite).length;

  void setQuery(String value) {
    if (_query == value) {
      return;
    }
    _query = value;
    notifyListeners();
  }

  void setCategory(String value) {
    if (_category == value) {
      return;
    }
    _category = value;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) {
      return;
    }
    final recipe = _recipes[index];
    _recipes[index] = recipe.copyWith(favorite: !recipe.favorite);
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void deleteRecipe(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }

  Recipe? findById(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }
}
