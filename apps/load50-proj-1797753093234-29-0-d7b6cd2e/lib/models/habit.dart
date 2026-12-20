import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    required this.createdOn,
    this.note = '',
  });

  final String id;
  final String name;
  final String emoji;
  final int colorValue;
  final String note;
  final DateTime createdOn;

  Color get color => Color(colorValue);

  Habit copyWith({
    String? name,
    String? emoji,
    int? colorValue,
    String? note,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colorValue: colorValue ?? this.colorValue,
      note: note ?? this.note,
      createdOn: createdOn,
    );
  }
}

@immutable
class HabitEmojiOption {
  const HabitEmojiOption(this.emoji, this.label);

  final String emoji;
  final String label;
}

const List<HabitEmojiOption> habitEmojiOptions = [
  HabitEmojiOption('💧', 'Water'),
  HabitEmojiOption('📖', 'Reading'),
  HabitEmojiOption('🏃', 'Movement'),
  HabitEmojiOption('🧘', 'Calm'),
  HabitEmojiOption('🥗', 'Nourish'),
  HabitEmojiOption('😴', 'Sleep'),
  HabitEmojiOption('🧹', 'Tidy'),
  HabitEmojiOption('✍️', 'Journal'),
  HabitEmojiOption('🎸', 'Music'),
  HabitEmojiOption('☀️', 'Morning'),
];

@immutable
class HabitAccentOption {
  const HabitAccentOption(this.label, this.value);

  final String label;
  final int value;

  Color get color => Color(value);
}

const List<HabitAccentOption> habitAccentOptions = [
  HabitAccentOption('Green', 0xFF2E6F56),
  HabitAccentOption('Blue', 0xFF2F6690),
  HabitAccentOption('Terracotta', 0xFFB85C2E),
  HabitAccentOption('Violet', 0xFF6B4EA8),
  HabitAccentOption('Berry', 0xFF9B3F6B),
  HabitAccentOption('Teal', 0xFF00796B),
  HabitAccentOption('Amber', 0xFF8A5A00),
];
