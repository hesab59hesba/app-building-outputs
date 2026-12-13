import 'package:flutter/foundation.dart';

@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.emoji,
    required this.title,
    required this.description,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
  });

  final String id;
  final String emoji;
  final String title;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  final bool isFavorite;

  Recipe copyWith({required bool isFavorite}) => Recipe(
        id: id,
        emoji: emoji,
        title: title,
        description: description,
        ingredients: ingredients,
        steps: steps,
        isFavorite: isFavorite,
      );
}
