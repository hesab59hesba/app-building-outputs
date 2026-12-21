import 'package:flutter/material.dart';

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.toneIndex,
    required this.createdOn,
  });

  final String id;
  final String name;
  final IconData icon;
  final int toneIndex;
  final DateTime createdOn;

  Habit copyWith({
    String? name,
    IconData? icon,
    int? toneIndex,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      toneIndex: toneIndex ?? this.toneIndex,
      createdOn: createdOn,
    );
  }
}
