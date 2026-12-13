import 'package:flutter/foundation.dart';

import 'models.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Lunch',
        amount: 12.40,
        category: ExpenseCategory.food,
        date: now,
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 25,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Movie tickets',
        amount: 18,
        category: ExpenseCategory.fun,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Electricity bill',
        amount: 63.20,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 3)),
      ),
    ]);
  }

  final List<Expense> _expenses = [];

  List<Expense> get expenses => List.unmodifiable(_expenses);

  double get total =>
      _expenses.fold(0.0, (sum, expense) => sum + expense.amount);

  double totalFor(ExpenseCategory category) => _expenses
      .where((expense) => expense.category == category)
      .fold(0.0, (sum, expense) => sum + expense.amount);

  void add({
    required String title,
    required double amount,
    required ExpenseCategory category,
  }) {
    _expenses.insert(
      0,
      Expense(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        amount: amount,
        category: category,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }
}
