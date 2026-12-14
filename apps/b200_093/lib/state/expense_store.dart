import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore({List<Expense>? seed}) : _expenses = seed ?? _defaultSeed();

  final List<Expense> _expenses;

  List<Expense> get expenses => List.unmodifiable(_expenses);

  double get total => _expenses.fold(0, (sum, expense) => sum + expense.amount);

  double totalFor(ExpenseCategory category) => _expenses
      .where((expense) => expense.category == category)
      .fold(0, (sum, expense) => sum + expense.amount);

  void add(Expense expense) {
    _expenses.insert(0, expense);
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }

  void clear() {
    _expenses.clear();
    notifyListeners();
  }

  static List<Expense> _defaultSeed() {
    final now = DateTime.now();
    return [
      Expense(
        id: 'seed-1',
        title: 'Groceries',
        amount: 54.20,
        category: ExpenseCategory.food,
        date: now,
      ),
      Expense(
        id: 'seed-2',
        title: 'Monthly bus pass',
        amount: 40.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Electricity bill',
        amount: 87.35,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Running shoes',
        amount: 120.00,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 6)),
      ),
    ];
  }
}
