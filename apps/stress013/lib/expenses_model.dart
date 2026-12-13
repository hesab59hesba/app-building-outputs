import 'package:flutter/foundation.dart' hide Category;

import 'models.dart';

class ExpensesModel extends ChangeNotifier {
  final List<Expense> _expenses = <Expense>[];

  List<Expense> get expenses {
    final List<Expense> copy = List<Expense>.of(_expenses);
    copy.sort((Expense a, Expense b) => b.date.compareTo(a.date));
    return copy;
  }

  double get total =>
      _expenses.fold(0.0, (double sum, Expense e) => sum + e.amount);

  Map<Category, double> get byCategory {
    final Map<Category, double> totals = <Category, double>{
      for (final Category category in Category.values) category: 0.0,
    };
    for (final Expense e in _expenses) {
      totals[e.category] = totals[e.category]! + e.amount;
    }
    return totals;
  }

  void add(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((Expense e) => e.id == id);
    notifyListeners();
  }
}
