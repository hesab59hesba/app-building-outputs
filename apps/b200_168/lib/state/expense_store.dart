import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore({List<Expense>? seed}) : _expenses = <Expense>[...?seed];

  factory ExpenseStore.seeded() {
    final DateTime now = DateTime.now();
    return ExpenseStore(
      seed: <Expense>[
        Expense(
          id: '1',
          title: 'Coffee with Sam',
          amount: 6.50,
          category: ExpenseCategory.food,
          date: now.subtract(const Duration(hours: 2)),
        ),
        Expense(
          id: '2',
          title: 'Groceries',
          amount: 42.75,
          category: ExpenseCategory.food,
          date: now.subtract(const Duration(hours: 6)),
        ),
        Expense(
          id: '3',
          title: 'Bus pass',
          amount: 20.00,
          category: ExpenseCategory.transport,
          date: now.subtract(const Duration(days: 1)),
        ),
        Expense(
          id: '4',
          title: 'Electricity bill',
          amount: 88.20,
          category: ExpenseCategory.bills,
          date: now.subtract(const Duration(days: 2)),
        ),
        Expense(
          id: '5',
          title: 'New headphones',
          amount: 59.99,
          category: ExpenseCategory.shopping,
          date: now.subtract(const Duration(days: 4)),
        ),
      ],
    );
  }

  static const double monthlyBudget = 500;

  final List<Expense> _expenses;
  ExpenseCategory? _filter;

  ExpenseCategory? get filter => _filter;

  List<Expense> get expenses {
    final List<Expense> sorted = <Expense>[..._expenses]
      ..sort((Expense a, Expense b) => b.date.compareTo(a.date));
    return List<Expense>.unmodifiable(sorted);
  }

  List<Expense> get visibleExpenses {
    final ExpenseCategory? active = _filter;
    if (active == null) {
      return expenses;
    }
    return expenses
        .where((Expense expense) => expense.category == active)
        .toList(growable: false);
  }

  double get total => _expenses.fold<double>(
        0,
        (double sum, Expense expense) => sum + expense.amount,
      );

  double get visibleTotal => visibleExpenses.fold<double>(
        0,
        (double sum, Expense expense) => sum + expense.amount,
      );

  double get budgetFraction =>
      (total / monthlyBudget).clamp(0.0, 1.0).toDouble();

  double get remaining => monthlyBudget - total;

  Map<ExpenseCategory, double> get totalsByCategory {
    final Map<ExpenseCategory, double> totals = <ExpenseCategory, double>{
      for (final ExpenseCategory category in ExpenseCategory.values)
        category: 0,
    };
    for (final Expense expense in _expenses) {
      totals[expense.category] = totals[expense.category]! + expense.amount;
    }
    return totals;
  }

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) {
      return;
    }
    _filter = category;
    notifyListeners();
  }

  void addExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  Expense? removeExpense(String id) {
    final int index = _expenses.indexWhere((Expense expense) => expense.id == id);
    if (index == -1) {
      return null;
    }
    final Expense removed = _expenses.removeAt(index);
    notifyListeners();
    return removed;
  }

  void clear() {
    if (_expenses.isEmpty) {
      return;
    }
    _expenses.clear();
    _filter = null;
    notifyListeners();
  }
}
