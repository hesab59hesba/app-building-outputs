import 'package:flutter/material.dart';

enum Category {
  food(Icons.restaurant, 'Food'),
  transport(Icons.directions_car, 'Transport'),
  shopping(Icons.shopping_bag, 'Shopping'),
  bills(Icons.receipt_long, 'Bills'),
  fun(Icons.sports_esports, 'Fun'),
  other(Icons.category, 'Other');

  const Category(this.icon, this.label);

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
  final Category category;
  final DateTime date;
}

const List<String> _monthAbbreviations = <String>[
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatMoney(double amount) => '\$${amount.toStringAsFixed(2)}';

String formatDate(DateTime date) =>
    '${_monthAbbreviations[date.month - 1]} ${date.day}, ${date.year}';
