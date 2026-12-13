import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = [];
  int _idCounter = 0;

  List<Expense> get expenses {
    final sorted = [..._expenses]..sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  double get total => _expenses.fold(0, (sum, e) => sum + e.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  void add(String title, double amount, ExpenseCategory category) {
    _expenses.add(
      Expense(
        id: 'e${_idCounter++}',
        title: title.isEmpty ? category.label : title,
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

  void _seed() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Groceries',
        amount: 23.40,
        category: ExpenseCategory.food,
        date: now,
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 12,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Movie tickets',
        amount: 18.50,
        category: ExpenseCategory.fun,
        date: now.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Electricity bill',
        amount: 42.75,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 5)),
      ),
    ]);
  }
}
