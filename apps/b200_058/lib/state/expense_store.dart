import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = <Expense>[];
  ExpenseCategory? _filter;

  ExpenseCategory? get filter => _filter;

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  List<Expense> get visibleExpenses {
    final current = _filter;
    if (current == null) {
      return expenses;
    }
    return _expenses
        .where((expense) => expense.category == current)
        .toList(growable: false);
  }

  double get visibleTotal =>
      visibleExpenses.fold<double>(0, (total, expense) => total + expense.amount);

  int get visibleCount => visibleExpenses.length;

  double get grandTotal =>
      _expenses.fold<double>(0, (total, expense) => total + expense.amount);

  int countFor(ExpenseCategory category) =>
      _expenses.where((expense) => expense.category == category).length;

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) {
      return;
    }
    _filter = category;
    notifyListeners();
  }

  void addExpense(Expense expense) {
    _expenses.add(expense);
    _sort();
    notifyListeners();
  }

  void removeExpense(Expense expense) {
    _expenses.removeWhere((item) => item.id == expense.id);
    notifyListeners();
  }

  void _sort() {
    _expenses.sort((a, b) => b.date.compareTo(a.date));
  }

  void _seed() {
    final now = DateTime.now();
    _expenses.addAll(<Expense>[
      Expense(
        id: 'seed-1',
        title: 'Coffee and croissant',
        amount: 8.50,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(hours: 2)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Monthly bus pass',
        amount: 42.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Weekly groceries',
        amount: 76.20,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Electricity bill',
        amount: 64.75,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 4)),
      ),
      Expense(
        id: 'seed-5',
        title: 'Cinema tickets',
        amount: 24.00,
        category: ExpenseCategory.fun,
        date: now.subtract(const Duration(days: 6)),
      ),
    ]);
    _sort();
  }
}
