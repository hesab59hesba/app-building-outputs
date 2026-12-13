import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant_rounded),
  transport('Transport', Icons.directions_car_rounded),
  shopping('Shopping', Icons.shopping_bag_rounded),
  bills('Bills', Icons.receipt_long_rounded),
  fun('Fun', Icons.sports_esports_rounded),
  other('Other', Icons.category_rounded);

  const ExpenseCategory(this.label, this.icon);

  final String label;
  final IconData icon;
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

  String get amountLabel => '\$${amount.toStringAsFixed(2)}';
}

const List<String> _monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatShortDate(DateTime date) =>
    '${_monthNames[date.month - 1]} ${date.day}';
