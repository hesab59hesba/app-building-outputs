import 'package:flutter/foundation.dart';

@immutable
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.emoji,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.description,
    required this.ingredients,
    required this.steps,
    this.favorite = false,
  });

  final String id;
  final String title;
  final String emoji;
  final String category;
  final int minutes;
  final int servings;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  final bool favorite;

  Recipe copyWith({
    String? id,
    String? title,
    String? emoji,
    String? category,
    int? minutes,
    int? servings,
    String? description,
    List<String>? ingredients,
    List<String>? steps,
    bool? favorite,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      category: category ?? this.category,
      minutes: minutes ?? this.minutes,
      servings: servings ?? this.servings,
      description: description ?? this.description,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      favorite: favorite ?? this.favorite,
    );
  }
}
