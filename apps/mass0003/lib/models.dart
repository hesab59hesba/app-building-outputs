import 'package:flutter/material.dart';

enum Category {
  food(Icons.restaurant_rounded, Colors.orange),
  transport(Icons.directions_car_rounded, Colors.blue),
  shopping(Icons.shopping_bag_rounded, Colors.purple),
  bills(Icons.receipt_long_rounded, Colors.redAccent),
  other(Icons.category_rounded, Colors.teal);

  const Category(this.icon, this.color);

  final IconData icon;
  final Color color;

  String get label => switch (this) {
        Category.food => 'Food',
        Category.transport => 'Transport',
        Category.shopping => 'Shopping',
        Category.bills => 'Bills',
        Category.other => 'Other',
      };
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

String formatAmount(double amount) => '\$${amount.toStringAsFixed(2)}';

String formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}';
}
