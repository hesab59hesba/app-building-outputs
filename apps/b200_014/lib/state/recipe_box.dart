import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe> recipes = const <Recipe>[]})
      : _recipes = List<Recipe>.of(recipes);

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = <String>{};
  final Map<String, Set<int>> _checkedIngredients = <String, Set<int>>{};

  String _query = '';
  String? _category;
  bool _favoritesOnly = false;

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);
  String get query => _query;
  String? get category => _category;
  bool get favoritesOnly => _favoritesOnly;
  int get favoriteCount => _favoriteIds.length;

  List<String> get categories {
    final List<String> result = <String>[];
    for (final Recipe recipe in _recipes) {
      if (!result.contains(recipe.category)) {
        result.add(recipe.category);
      }
    }
    result.sort();
    return result;
  }

  List<Recipe> get visibleRecipes {
    final String needle = _query.trim().toLowerCase();
    return _recipes.where((Recipe recipe) {
      if (_favoritesOnly && !_favoriteIds.contains(recipe.id)) {
        return false;
      }
      if (_category != null && recipe.category != _category) {
        return false;
      }
      if (needle.isEmpty) {
        return true;
      }
      return recipe.title.toLowerCase().contains(needle) ||
          recipe.category.toLowerCase().contains(needle) ||
          recipe.description.toLowerCase().contains(needle) ||
          recipe.ingredients
              .any((String item) => item.toLowerCase().contains(needle));
    }).toList(growable: false);
  }

  bool isFavorite(String recipeId) => _favoriteIds.contains(recipeId);

  void toggleFavorite(String recipeId) {
    if (!_favoriteIds.remove(recipeId)) {
      _favoriteIds.add(recipeId);
    }
    notifyListeners();
  }

  bool isIngredientChecked(String recipeId, int index) =>
      _checkedIngredients[recipeId]?.contains(index) ?? false;

  int preparedCount(String recipeId) =>
      _checkedIngredients[recipeId]?.length ?? 0;

  void toggleIngredient(String recipeId, int index) {
    final Set<int> checked =
        _checkedIngredients.putIfAbsent(recipeId, () => <int>{});
    if (!checked.remove(index)) {
      checked.add(index);
    }
    notifyListeners();
  }

  void resetPrepared(String recipeId) {
    final Set<int>? checked = _checkedIngredients[recipeId];
    if (checked == null || checked.isEmpty) {
      return;
    }
    checked.clear();
    notifyListeners();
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

  void setFavoritesOnly(bool value) {
    if (_favoritesOnly == value) {
      return;
    }
    _favoritesOnly = value;
    notifyListeners();
  }

  void resetFilters() {
    if (_query.isEmpty && _category == null && !_favoritesOnly) {
      return;
    }
    _query = '';
    _category = null;
    _favoritesOnly = false;
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }
}
