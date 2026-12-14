import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Groceries',
        amount: 42.75,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 0)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 18.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Cinema tickets',
        amount: 24.50,
        category: ExpenseCategory.entertainment,
        date: now.subtract(const Duration(days: 2)),
      ),
    ]);
  }

  final List<Expense> _expenses = [];

  List<Expense> get expenses {
    final list = [..._expenses];
    list.sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(list);
  }

  double get total => _expenses.fold<double>(0, (sum, e) => sum + e.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      totals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    return totals;
  }

  double totalFor(ExpenseCategory category) {
    return _expenses
        .where((expense) => expense.category == category)
        .fold<double>(0, (sum, expense) => sum + expense.amount);
  }

  void addExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void removeExpense(Expense expense) {
    _expenses.removeWhere((item) => item.id == expense.id);
    notifyListeners();
  }

  void restoreExpense(Expense expense) {
    if (_expenses.any((item) => item.id == expense.id)) return;
    _expenses.add(expense);
    notifyListeners();
  }
}
