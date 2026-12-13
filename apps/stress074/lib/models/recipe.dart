import 'package:flutter/foundation.dart';

@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final bool isFavorite;

  Recipe copyWith({bool? isFavorite}) => Recipe(
        id: id,
        title: title,
        category: category,
        description: description,
        minutes: minutes,
        servings: servings,
        ingredients: ingredients,
        steps: steps,
        isFavorite: isFavorite ?? this.isFavorite,
      );
}
