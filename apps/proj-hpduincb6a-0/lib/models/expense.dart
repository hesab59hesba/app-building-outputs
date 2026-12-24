import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('طعام', Icons.restaurant_outlined),
  transport('مواصلات', Icons.directions_bus_outlined),
  shopping('مشتريات', Icons.shopping_bag_outlined),
  bills('فواتير', Icons.receipt_long_outlined),
  health('صحة', Icons.medical_services_outlined),
  entertainment('ترفيه', Icons.sports_esports_outlined),
  other('أخرى', Icons.more_horiz_rounded);

  const ExpenseCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static ExpenseCategory fromName(Object? name) {
    for (final category in ExpenseCategory.values) {
      if (category.name == name) return category;
    }
    return ExpenseCategory.other;
  }
}

@immutable
class Expense {
  const Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.note,
    required this.date,
    required this.createdAt,
  });

  final String id;
  final double amount;
  final ExpenseCategory category;
  final String note;
  final DateTime date;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'category': category.name,
        'note': note,
        'date': date.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  static Expense? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final amount = raw['amount'];
    if (id is! String || id.isEmpty || amount is! num) return null;
    final dateRaw = raw['date'];
    final date = dateRaw is String ? DateTime.tryParse(dateRaw) : null;
    if (date == null) return null;
    final createdRaw = raw['createdAt'];
    final createdAt =
        (createdRaw is String ? DateTime.tryParse(createdRaw) : null) ?? date;
    final note = raw['note'];
    return Expense(
      id: id,
      amount: amount.toDouble(),
      category: ExpenseCategory.fromName(raw['category']),
      note: note is String ? note : '',
      date: DateTime(date.year, date.month, date.day),
      createdAt: createdAt,
    );
  }
}
