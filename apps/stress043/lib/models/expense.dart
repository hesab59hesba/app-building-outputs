import 'package:flutter/material.dart';

enum ExpenseCategory {
  food(Icons.restaurant_rounded, 'Food'),
  transport(Icons.directions_bus_rounded, 'Transport'),
  shopping(Icons.shopping_bag_rounded, 'Shopping'),
  bills(Icons.receipt_long_rounded, 'Bills'),
  fun(Icons.sports_esports_rounded, 'Fun'),
  health(Icons.favorite_rounded, 'Health'),
  other(Icons.category_rounded, 'Other');

  const ExpenseCategory(this.icon, this.label);

  final IconData icon;
  final String label;
}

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
  final ExpenseCategory category;
  final DateTime date;
}

String formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

String formatAmount(double amount) {
  return '\$${amount.toStringAsFixed(2)}';
}
