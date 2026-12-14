import 'package:flutter/foundation.dart';

import 'recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore({List<Recipe>? seedRecipes})
      : _recipes = List<Recipe>.of(seedRecipes ?? demoRecipes);

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = <String>{};
  String _query = '';
  String _selectedCategory = 'All';

  List<Recipe> get allRecipes => List<Recipe>.unmodifiable(_recipes);

  String get query => _query;

  String get selectedCategory => _selectedCategory;

  int get favoriteCount => _favoriteIds.length;

  List<String> get categories {
    final Set<String> values = <String>{
      for (final Recipe recipe in _recipes) recipe.category,
    };
    return <String>['All', ...values];
  }

  List<Recipe> get recipes {
    final String normalized = _query.trim().toLowerCase();
    return _recipes.where((Recipe recipe) {
      final bool matchesCategory =
          _selectedCategory == 'All' || recipe.category == _selectedCategory;
      final bool matchesQuery = normalized.isEmpty ||
          recipe.title.toLowerCase().contains(normalized) ||
          recipe.description.toLowerCase().contains(normalized) ||
          recipe.ingredients
              .any((String item) => item.toLowerCase().contains(normalized));
      return matchesCategory && matchesQuery;
    }).toList(growable: false);
  }

  Recipe? recipeById(String id) {
    for (final Recipe recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void setQuery(String value) {
    if (_query == value) {
      return;
    }
    _query = value;
    notifyListeners();
  }

  void setCategory(String value) {
    if (_selectedCategory == value) {
      return;
    }
    _selectedCategory = value;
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

  void removeRecipe(String id) {
    _recipes.removeWhere((Recipe recipe) => recipe.id == id);
    _favoriteIds.remove(id);
    notifyListeners();
  }
}
