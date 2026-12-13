import 'package:flutter/material.dart';

/// Spending categories with an icon and color used across the UI.
enum Category {
  food(Icons.restaurant, Colors.orange),
  transport(Icons.directions_bus, Colors.blue),
  shopping(Icons.shopping_bag, Colors.purple),
  bills(Icons.receipt_long, Colors.red),
  fun(Icons.sports_esports, Colors.teal),
  health(Icons.favorite, Colors.green),
  other(Icons.category, Colors.blueGrey);

  final IconData icon;
  final Color color;

  const Category(this.icon, this.color);

  String get label => switch (this) {
        Category.food => 'Food',
        Category.transport => 'Transport',
        Category.shopping => 'Shopping',
        Category.bills => 'Bills',
        Category.fun => 'Fun',
        Category.health => 'Health',
        Category.other => 'Other',
      };
}

/// A single spending entry.
class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final Category category;
  final DateTime date;
}
