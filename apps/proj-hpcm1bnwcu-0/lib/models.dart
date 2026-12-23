import 'package:flutter/material.dart';

class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
}

const List<ExpenseCategory> kCategories = <ExpenseCategory>[
  ExpenseCategory(
    id: 'food',
    label: 'طعام وشراب',
    icon: Icons.restaurant_rounded,
    color: Color(0xFFC0562A),
  ),
  ExpenseCategory(
    id: 'transport',
    label: 'مواصلات',
    icon: Icons.directions_bus_rounded,
    color: Color(0xFF2F6BB0),
  ),
  ExpenseCategory(
    id: 'groceries',
    label: 'بقالة',
    icon: Icons.local_grocery_store_rounded,
    color: Color(0xFF2E7D5B),
  ),
  ExpenseCategory(
    id: 'bills',
    label: 'فواتير',
    icon: Icons.receipt_long_rounded,
    color: Color(0xFF6B4FBB),
  ),
  ExpenseCategory(
    id: 'shopping',
    label: 'تسوق',
    icon: Icons.shopping_bag_rounded,
    color: Color(0xFFB23A6B),
  ),
  ExpenseCategory(
    id: 'health',
    label: 'صحة',
    icon: Icons.medical_services_rounded,
    color: Color(0xFF0F7C7C),
  ),
  ExpenseCategory(
    id: 'fun',
    label: 'ترفيه',
    icon: Icons.sports_esports_rounded,
    color: Color(0xFFB7791F),
  ),
  ExpenseCategory(
    id: 'other',
    label: 'أخرى',
    icon: Icons.category_rounded,
    color: Color(0xFF5C6670),
  ),
];

ExpenseCategory categoryById(String id) {
  for (final category in kCategories) {
    if (category.id == id) return category;
  }
  return kCategories.last;
}

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final String categoryId;
  final DateTime date;

  Expense copyWith({
    String? title,
    double? amount,
    String? categoryId,
    DateTime? date,
  }) {
    return Expense(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
    );
  }
}
