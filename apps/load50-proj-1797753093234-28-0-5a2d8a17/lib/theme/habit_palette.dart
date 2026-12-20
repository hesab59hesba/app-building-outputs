import 'package:flutter/material.dart';

class HabitPalette {
  HabitPalette._();

  static const int count = 6;

  static const List<String> names = [
    'Teal',
    'Indigo',
    'Amber',
    'Rose',
    'Violet',
    'Sky',
  ];

  static const List<Color> _lightAccents = [
    Color(0xFF00695C),
    Color(0xFF3949AB),
    Color(0xFF965A00),
    Color(0xFFB0245B),
    Color(0xFF6A3FB5),
    Color(0xFF1565C0),
  ];

  static const List<Color> _darkAccents = [
    Color(0xFF63D8C5),
    Color(0xFFB0BAFF),
    Color(0xFFF6BD70),
    Color(0xFFFFA8C5),
    Color(0xFFD3B4FF),
    Color(0xFF93C8FF),
  ];

  static String nameAt(int index) => names[index % count];

  static Color accentFor(BuildContext context, int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? _darkAccents : _lightAccents;
    return palette[index % count];
  }
}
