import 'package:flutter/material.dart';

IconData categoryIcon(String category) {
  switch (category.toLowerCase()) {
    case 'breakfast':
      return Icons.free_breakfast;
    case 'main':
      return Icons.restaurant;
    case 'salad':
      return Icons.eco;
    case 'soup':
      return Icons.soup_kitchen;
    case 'baking':
      return Icons.cake;
    case 'dessert':
      return Icons.icecream;
    default:
      return Icons.dining;
  }
}
