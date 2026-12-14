import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant_outlined, Color(0xFFEF6C00)),
  transport('Transport', Icons.directions_bus_outlined, Color(0xFF1565C0)),
  shopping('Shopping', Icons.shopping_bag_outlined, Color(0xFFAD1457)),
  bills('Bills', Icons.receipt_long_outlined, Color(0xFF6A1B9A)),
  health('Health', Icons.medication_outlined, Color(0xFF2E7D32)),
  fun('Entertainment', Icons.movie_outlined, Color(0xFF00838F)),
  other('Other', Icons.category_outlined, Color(0xFF546E7A));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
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

const List<String> _months = <String>[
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

String formatMoney(double value) => '\$${value.toStringAsFixed(2)}';

String formatExpenseDate(DateTime date) {
  final String month = _months[date.month - 1];
  return '$month ${date.day}';
}
