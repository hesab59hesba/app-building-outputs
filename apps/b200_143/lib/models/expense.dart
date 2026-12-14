import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', '🍔', Icons.lunch_dining),
  transport('Transport', '🚌', Icons.directions_bus),
  shopping('Shopping', '🛍️', Icons.shopping_bag),
  bills('Bills', '🧾', Icons.receipt_long),
  entertainment('Fun', '🎬', Icons.movie),
  health('Health', '💊', Icons.medical_services),
  other('Other', '📦', Icons.category);

  const ExpenseCategory(this.label, this.emoji, this.icon);

  final String label;
  final String emoji;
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
}

String formatMoney(double value) => '\$${value.toStringAsFixed(2)}';

String formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}
