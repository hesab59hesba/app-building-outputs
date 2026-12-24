import 'package:flutter/material.dart';

enum BookCategory {
  novel(
    key: 'novel',
    icon: Icons.auto_stories_rounded,
    coverColors: [Color(0xFF1C3A5A), Color(0xFF09182B)],
  ),
  shortStories(
    key: 'short_stories',
    icon: Icons.collections_bookmark_rounded,
    coverColors: [Color(0xFF53303F), Color(0xFF20131C)],
  ),
  poetry(
    key: 'poetry',
    icon: Icons.edit_note_rounded,
    coverColors: [Color(0xFF403B63), Color(0xFF17172E)],
  ),
  history(
    key: 'history',
    icon: Icons.account_balance_rounded,
    coverColors: [Color(0xFF56432A), Color(0xFF251A10)],
  ),
  philosophy(
    key: 'philosophy',
    icon: Icons.psychology_alt_rounded,
    coverColors: [Color(0xFF1F4B4B), Color(0xFF0A2224)],
  ),
  selfGrowth(
    key: 'self_growth',
    icon: Icons.spa_rounded,
    coverColors: [Color(0xFF3D5030), Color(0xFF182514)],
  ),
  sciFi(
    key: 'scifi',
    icon: Icons.rocket_launch_rounded,
    coverColors: [Color(0xFF203A68), Color(0xFF091630)],
  ),
  mystery(
    key: 'mystery',
    icon: Icons.travel_explore_rounded,
    coverColors: [Color(0xFF422E52), Color(0xFF170F22)],
  ),
  other(
    key: 'other',
    icon: Icons.menu_book_rounded,
    coverColors: [Color(0xFF2D4057), Color(0xFF0F1B2B)],
  );

  const BookCategory({
    required this.key,
    required this.icon,
    required this.coverColors,
  });

  final String key;
  final IconData icon;
  final List<Color> coverColors;

  static BookCategory fromKey(String? key) {
    for (final category in values) {
      if (category.key == key) return category;
    }
    return other;
  }

  static const List<BookCategory> ordered = [
    novel,
    shortStories,
    poetry,
    history,
    philosophy,
    selfGrowth,
    sciFi,
    mystery,
    other,
  ];
}
