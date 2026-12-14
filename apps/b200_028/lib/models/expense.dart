import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant, Color(0xFFE53935)),
  transport('Transport', Icons.directions_bus, Color(0xFF1E88E5)),
  shopping('Shopping', Icons.shopping_bag_outlined, Color(0xFF8E24AA)),
  bills('Bills', Icons.receipt_long_outlined, Color(0xFFF57C00)),
  entertainment('Entertainment', Icons.movie_outlined, Color(0xFF00897B)),
  other('Other', Icons.category_outlined, Color(0xFF546E7A));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class Expense {
  Expense({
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

const _months = [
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

String formatDate(DateTime date) {
  return '${_months[date.month - 1]} ${date.day}';
}
