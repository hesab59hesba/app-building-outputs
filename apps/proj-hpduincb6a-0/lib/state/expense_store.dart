import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../format.dart';
import '../models/expense.dart';

/// Holds the ledger in memory and mirrors every change to on-device storage.
class ExpenseStore extends ChangeNotifier {
  ExpenseStore({SharedPreferences? preferences}) : _preferences = preferences;

  static const String storageKey = 'masarifi.expenses.v1';

  SharedPreferences? _preferences;
  final List<Expense> _expenses = [];
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  List<Expense> get expenses => List.unmodifiable(_expenses);

  Future<void> load() async {
    try {
      final prefs = _preferences ?? await SharedPreferences.getInstance();
      _preferences = prefs;
      final raw = prefs.getString(storageKey);
      _expenses.clear();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            final expense = Expense.fromJson(item);
            if (expense != null && expense.amount > 0) _expenses.add(expense);
          }
        }
      }
      _sort();
    } catch (_) {
      // Corrupt or unavailable storage: start with an empty ledger.
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    _expenses.add(expense);
    _sort();
    notifyListeners();
    await _persist();
  }

  Future<void> removeExpense(Expense expense) async {
    _expenses.removeWhere((item) => item.id == expense.id);
    notifyListeners();
    await _persist();
  }

  Future<void> restoreExpense(Expense expense) async {
    if (_expenses.any((item) => item.id == expense.id)) return;
    _expenses.add(expense);
    _sort();
    notifyListeners();
    await _persist();
  }

  List<Expense> expensesInMonth(DateTime month) => _expenses
      .where((expense) => isSameMonth(expense.date, month))
      .toList(growable: false);

  double totalInMonth(DateTime month) {
    var total = 0.0;
    for (final expense in _expenses) {
      if (isSameMonth(expense.date, month)) total += expense.amount;
    }
    return total;
  }

  void _sort() {
    _expenses.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      if (byDate != 0) return byDate;
      return b.createdAt.compareTo(a.createdAt);
    });
  }

  Future<void> _persist() async {
    try {
      final prefs = _preferences ?? await SharedPreferences.getInstance();
      _preferences = prefs;
      final payload = jsonEncode(
        _expenses.map((expense) => expense.toJson()).toList(growable: false),
      );
      await prefs.setString(storageKey, payload);
    } catch (_) {
      // Keep the in-memory state even when a disk write fails.
    }
  }
}
