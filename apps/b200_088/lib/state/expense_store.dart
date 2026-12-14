import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore.seeded() {
    _seed();
  }

  final List<Expense> _expenses = <Expense>[];

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  double get total =>
      _expenses.fold<double>(0, (sum, expense) => sum + expense.amount);

  double get monthTotal {
    final now = DateTime.now();
    return _expenses
        .where(
          (expense) =>
              expense.date.year == now.year && expense.date.month == now.month,
        )
        .fold<double>(0, (sum, expense) => sum + expense.amount);
  }

  int get monthCount {
    final now = DateTime.now();
    return _expenses
        .where(
          (expense) =>
              expense.date.year == now.year && expense.date.month == now.month,
        )
        .length;
  }

  double totalFor(ExpenseCategory category) => _expenses
      .where((expense) => expense.category == category)
      .fold<double>(0, (sum, expense) => sum + expense.amount);

  int countFor(ExpenseCategory category) =>
      _expenses.where((expense) => expense.category == category).length;

  void addExpense(Expense expense) {
    _expenses.add(expense);
    _sortNewestFirst();
    notifyListeners();
  }

  Expense? removeExpense(String id) {
    final index = _expenses.indexWhere((expense) => expense.id == id);
    if (index == -1) {
      return null;
    }
    final removed = _expenses.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreExpense(Expense expense) {
    if (_expenses.any((item) => item.id == expense.id)) {
      return;
    }
    _expenses.add(expense);
    _sortNewestFirst();
    notifyListeners();
  }

  void clear() {
    if (_expenses.isEmpty) {
      return;
    }
    _expenses.clear();
    notifyListeners();
  }

  void _sortNewestFirst() {
    _expenses.sort((a, b) => b.date.compareTo(a.date));
  }

  void _seed() {
    final now = DateTime.now();
    _expenses.addAll(<Expense>[
      Expense(
        id: 'seed-1',
        title: 'Coffee at Corner Cafe',
        amount: 4.80,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(hours: 2, minutes: 20)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Metro card top-up',
        amount: 20,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1, hours: 3)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Grocery run',
        amount: 48.35,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 2, hours: 5)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Movie night',
        amount: 14,
        category: ExpenseCategory.entertainment,
        date: now.subtract(const Duration(days: 3, hours: 1)),
      ),
      Expense(
        id: 'seed-5',
        title: 'New running shoes',
        amount: 85.99,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 4, hours: 6)),
      ),
      Expense(
        id: 'seed-6',
        title: 'Electricity bill',
        amount: 62.10,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 6, hours: 4)),
      ),
    ]);
    _sortNewestFirst();
  }
}
