import 'package:flutter/foundation.dart';

import '../models/expense.dart';

/// In-memory store of expenses. Seeded with a few samples so the UI has
/// something to show on first launch.
class ExpenseStore extends ChangeNotifier {
  final List<Expense> _expenses = [];

  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Coffee',
        amount: 3.75,
        category: ExpenseCategory.food,
        date: now,
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 28,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Movie night',
        amount: 14.5,
        category: ExpenseCategory.fun,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Electricity bill',
        amount: 61.2,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 4)),
      ),
    ]);
  }

  List<Expense> get expenses {
    final sorted = List<Expense>.of(_expenses);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  double get total =>
      _expenses.fold(0, (sum, expense) => sum + expense.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  void add(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }
}
