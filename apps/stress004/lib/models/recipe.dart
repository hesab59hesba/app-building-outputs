import 'package:flutter/foundation.dart';

@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String description;
  final String emoji;
  final List<String> ingredients;
  final List<String> steps;
  final bool isFavorite;

  Recipe copyWith({bool? isFavorite}) {
    return Recipe(
      id: id,
      title: title,
      description: description,
      emoji: emoji,
      ingredients: ingredients,
      steps: steps,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
