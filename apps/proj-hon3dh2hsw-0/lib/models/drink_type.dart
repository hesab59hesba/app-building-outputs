import 'package:flutter/material.dart';

/// A kind of drink with a hydration factor: how much of its volume
/// actually counts toward the daily hydration goal.
class DrinkType {
  const DrinkType({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.hydrationFactor,
    required this.defaultAmountMl,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final double hydrationFactor;
  final int defaultAmountMl;

  /// Hydrating milliliters for [amountMl] (defaults to the standard serving).
  int hydrationMl([int? amountMl]) =>
      ((amountMl ?? defaultAmountMl) * hydrationFactor).round();
}
