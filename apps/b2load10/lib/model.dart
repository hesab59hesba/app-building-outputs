import 'package:flutter/foundation.dart';

enum Category { length, weight }

class Unit {
  final String name;
  final String symbol;

  /// Value of 1 of this unit in the category's base unit (meter / kilogram).
  final double factor;

  const Unit(this.name, this.symbol, this.factor);
}

const Map<Category, List<Unit>> unitsByCategory = {
  Category.length: [
    Unit('Meters', 'm', 1),
    Unit('Kilometers', 'km', 1000),
    Unit('Centimeters', 'cm', 0.01),
    Unit('Millimeters', 'mm', 0.001),
    Unit('Feet', 'ft', 0.3048),
    Unit('Inches', 'in', 0.0254),
    Unit('Yards', 'yd', 0.9144),
    Unit('Miles', 'mi', 1609.344),
  ],
  Category.weight: [
    Unit('Kilograms', 'kg', 1),
    Unit('Grams', 'g', 0.001),
    Unit('Milligrams', 'mg', 0.000001),
    Unit('Metric tons', 't', 1000),
    Unit('Pounds', 'lb', 0.45359237),
    Unit('Ounces', 'oz', 0.028349523125),
    Unit('Stones', 'st', 6.35029318),
  ],
};

class ConverterModel extends ChangeNotifier {
  Category _category = Category.length;
  String _input = '1';
  Unit _from = unitsByCategory[Category.length]![0];
  Unit _to = unitsByCategory[Category.length]![4];

  Category get category => _category;
  String get input => _input;
  Unit get from => _from;
  Unit get to => _to;
  List<Unit> get units => unitsByCategory[_category]!;

  double? get value => double.tryParse(_input.trim().replaceAll(',', '.'));

  double get result => (value ?? 0) * _from.factor / _to.factor;

  bool get hasError => _input.trim().isNotEmpty && value == null;

  void setInput(String text) {
    if (_input == text) return;
    _input = text;
    notifyListeners();
  }

  void setCategory(Category category) {
    if (_category == category) return;
    _category = category;
    final units = unitsByCategory[category]!;
    _from = units[0];
    _to = units[4];
    notifyListeners();
  }

  void setFrom(Unit? unit) {
    if (unit == null || _from == unit) return;
    _from = unit;
    notifyListeners();
  }

  void setTo(Unit? unit) {
    if (unit == null || _to == unit) return;
    _to = unit;
    notifyListeners();
  }

  void swap() {
    final tmp = _from;
    _from = _to;
    _to = tmp;
    notifyListeners();
  }
}

String formatNumber(double v) {
  if (v == 0) return '0';
  if (v.abs() >= 1e15 || v.abs() < 1e-6) return v.toStringAsExponential(4);
  var s = v.toStringAsFixed(6);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return s;
}
