import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant, Color(0xFFEF6C00)),
  transport('Transport', Icons.directions_bus, Color(0xFF1565C0)),
  shopping('Shopping', Icons.shopping_bag, Color(0xFF7B1FA2)),
  bills('Bills', Icons.receipt_long, Color(0xFFC62828)),
  fun('Entertainment', Icons.movie, Color(0xFF00838F)),
  other('Other', Icons.category, Color(0xFF5D4037));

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
