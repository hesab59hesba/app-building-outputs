import 'package:flutter/foundation.dart' hide Category;

import '../models/expense.dart';

/// In-memory store of expenses. Notifies listeners on every mutation so the
/// UI can rebuild via [ListenableBuilder].
class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Groceries',
        amount: 42.50,
        category: Category.food,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 18,
        category: Category.transport,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Cinema tickets',
        amount: 24,
        category: Category.fun,
        date: now.subtract(const Duration(days: 4)),
      ),
    ]);
  }

  final List<Expense> _expenses = [];

  /// Newest-first snapshot of all expenses.
  List<Expense> get expenses {
    final sorted = List<Expense>.of(_expenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  double get total =>
      _expenses.fold(0, (sum, expense) => sum + expense.amount);

  double get totalThisMonth {
    final now = DateTime.now();
    return _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0, (sum, expense) => sum + expense.amount);
  }

  Map<Category, double> get totalsByCategory {
    final totals = <Category, double>{};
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
