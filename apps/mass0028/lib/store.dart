import 'package:flutter/foundation.dart';

import 'models.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-coffee',
        title: 'Coffee',
        amount: 4.80,
        category: ExpenseCategory.food,
        date: now,
      ),
      Expense(
        id: 'seed-groceries',
        title: 'Groceries',
        amount: 42.70,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-fuel',
        title: 'Fuel',
        amount: 31.20,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-cinema',
        title: 'Cinema tickets',
        amount: 14.50,
        category: ExpenseCategory.fun,
        date: now.subtract(const Duration(days: 4)),
      ),
      Expense(
        id: 'seed-electricity',
        title: 'Electricity bill',
        amount: 65.20,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 6)),
      ),
    ]);
  }

  final List<Expense> _expenses = [];

  List<Expense> get expenses => List.unmodifiable(_expenses);

  double get total =>
      _expenses.fold(0.0, (sum, expense) => sum + expense.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  void addExpense(Expense expense) {
    _expenses.add(expense);
    _expenses.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  void deleteExpense(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }
}
