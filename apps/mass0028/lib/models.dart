import 'package:flutter/material.dart';

enum ExpenseCategory {
  food(Icons.restaurant_rounded, 'Food', Colors.orange),
  transport(Icons.directions_car_rounded, 'Transport', Colors.blue),
  shopping(Icons.shopping_bag_rounded, 'Shopping', Colors.purple),
  bills(Icons.receipt_long_rounded, 'Bills', Colors.redAccent),
  fun(Icons.sports_esports_rounded, 'Fun', Colors.teal),
  other(Icons.category_rounded, 'Other', Colors.blueGrey);

  const ExpenseCategory(this.icon, this.label, this.color);

  final IconData icon;
  final String label;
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

const List<String> _monthAbbrs = [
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

String shortDate(DateTime date) => '${_monthAbbrs[date.month - 1]} ${date.day}';

String money(double amount) => '\$${amount.toStringAsFixed(2)}';
