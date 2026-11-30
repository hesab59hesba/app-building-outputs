import 'package:flutter/material.dart';

/// An earnable badge.
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.earned,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool earned;
}
