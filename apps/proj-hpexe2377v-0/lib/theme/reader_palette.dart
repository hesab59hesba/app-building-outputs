import 'package:flutter/material.dart';

import '../models/reader_document.dart';
import '../models/reading_preferences.dart';

class ReaderPalette {
  const ReaderPalette({
    required this.background,
    required this.foreground,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.chip,
    required this.divider,
    required this.isDark,
  });

  final Color background;
  final Color foreground;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color chip;
  final Color divider;
  final bool isDark;

  static const ReaderPalette paper = ReaderPalette(
    background: Color(0xFFF8F2E6),
    foreground: Color(0xFF2B2923),
    muted: Color(0xFF736C5E),
    accent: Color(0xFF236457),
    onAccent: Color(0xFFFFFFFF),
    chip: Color(0xFFEFE6D4),
    divider: Color(0xFFDED3BE),
    isDark: false,
  );

  static const ReaderPalette light = ReaderPalette(
    background: Color(0xFFFFFFFF),
    foreground: Color(0xFF1A1C1B),
    muted: Color(0xFF656B67),
    accent: Color(0xFF0B6B5A),
    onAccent: Color(0xFFFFFFFF),
    chip: Color(0xFFEEF3F0),
    divider: Color(0xFFD9E0DC),
    isDark: false,
  );

  static const ReaderPalette dark = ReaderPalette(
    background: Color(0xFF101513),
    foreground: Color(0xFFECE9E1),
    muted: Color(0xFFA7B0AA),
    accent: Color(0xFF8FD6C4),
    onAccent: Color(0xFF06382F),
    chip: Color(0xFF1B2522),
    divider: Color(0xFF2C3834),
    isDark: true,
  );

  static ReaderPalette resolve(ReaderTone tone, Brightness brightness) {
    switch (tone) {
      case ReaderTone.auto:
        return brightness == Brightness.dark ? dark : paper;
      case ReaderTone.paper:
        return paper;
      case ReaderTone.light:
        return light;
      case ReaderTone.dark:
        return dark;
    }
  }

  static Color swatchFor(ReaderTone tone, Brightness brightness) {
    switch (tone) {
      case ReaderTone.auto:
        return brightness == Brightness.dark
            ? const Color(0xFF5E8C80)
            : const Color(0xFFD8C7A6);
      case ReaderTone.paper:
        return paper.background;
      case ReaderTone.light:
        return light.background;
      case ReaderTone.dark:
        return dark.background;
    }
  }
}

class CoverSwatch {
  const CoverSwatch({
    required this.background,
    required this.foreground,
    required this.accent,
  });

  final Color background;
  final Color foreground;
  final Color accent;

  static CoverSwatch of(CoverTone tone, ColorScheme scheme) {
    final seed = switch (tone) {
      CoverTone.sage => const Color(0xFF4E9B84),
      CoverTone.amber => const Color(0xFFD6973F),
      CoverTone.rose => const Color(0xFFC77A86),
      CoverTone.sky => const Color(0xFF5B93B5),
      CoverTone.lilac => const Color(0xFF8E7BC0),
    };
    final dark = scheme.brightness == Brightness.dark;
    final background = Color.alphaBlend(
      seed.withValues(alpha: dark ? 0.32 : 0.2),
      scheme.surfaceContainerHigh,
    );
    final foreground = dark
        ? Color.lerp(seed, Colors.white, 0.4)!
        : Color.lerp(seed, Colors.black, 0.32)!;
    return CoverSwatch(
      background: background,
      foreground: foreground,
      accent: seed,
    );
  }
}
