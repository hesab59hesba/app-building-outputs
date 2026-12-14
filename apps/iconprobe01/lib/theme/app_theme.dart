import 'package:flutter/material.dart';

import '../models/note.dart';

/// The named theme for Icon Probe: "Ink & Parchment".
///
/// A crafted utility palette built around warm paper, dark ink and a single
/// vivid persimmon accent. Every surface is derived from the same family so
/// light and dark feel like two moods of one object.
abstract final class AppTheme {
  static const Color parchment = Color(0xFFF4EFE6);
  static const Color ink = Color(0xFF1C1A17);
  static const Color persimmon = Color(0xFFB23A1E);
  static const Color fern = Color(0xFF256A57);

  static const Color darkBackground = Color(0xFF14110D);
  static const Color darkInk = Color(0xFFF3EDE2);

  static ThemeData light() => _base(
        brightness: Brightness.light,
        scheme: _lightScheme,
      );

  static ThemeData dark() => _base(
        brightness: Brightness.dark,
        scheme: _darkScheme,
      );

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: persimmon,
    onPrimary: Color(0xFFFFF8F4),
    primaryContainer: Color(0xFFF6D9CC),
    onPrimaryContainer: Color(0xFF3A1306),
    secondary: fern,
    onSecondary: Color(0xFFF2FBF6),
    secondaryContainer: Color(0xFFCFE9DF),
    onSecondaryContainer: Color(0xFF06251C),
    tertiary: Color(0xFF8A6A1F),
    onTertiary: Color(0xFFFFFBF0),
    tertiaryContainer: Color(0xFFF5E6BF),
    onTertiaryContainer: Color(0xFF2C2104),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: parchment,
    onSurface: ink,
    surfaceContainerLowest: Color(0xFFFFFCF6),
    surfaceContainerLow: Color(0xFFFBF8F2),
    surfaceContainer: Color(0xFFEFE8DC),
    surfaceContainerHigh: Color(0xFFE8DFD1),
    surfaceContainerHighest: Color(0xFFE1D6C5),
    onSurfaceVariant: Color(0xFF5E564A),
    outline: Color(0xFF8A7F6E),
    outlineVariant: Color(0xFFD8CDBB),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF34302A),
    onInverseSurface: parchment,
    inversePrimary: Color(0xFFFFB59E),
    surfaceTint: persimmon,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFF9A78),
    onPrimary: Color(0xFF4A1503),
    primaryContainer: Color(0xFF6E2A12),
    onPrimaryContainer: Color(0xFFFFDACC),
    secondary: Color(0xFF7FD6BC),
    onSecondary: Color(0xFF00382B),
    secondaryContainer: Color(0xFF0E4C3C),
    onSecondaryContainer: Color(0xFFB6F0DF),
    tertiary: Color(0xFFE7C56A),
    onTertiary: Color(0xFF3A2E06),
    tertiaryContainer: Color(0xFF544413),
    onTertiaryContainer: Color(0xFFF8E3A8),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: darkBackground,
    onSurface: darkInk,
    surfaceContainerLowest: Color(0xFF0F0D0A),
    surfaceContainerLow: Color(0xFF1C1813),
    surfaceContainer: Color(0xFF221D17),
    surfaceContainerHigh: Color(0xFF2A241D),
    surfaceContainerHighest: Color(0xFF332C24),
    onSurfaceVariant: Color(0xFFC9BEAD),
    outline: Color(0xFF948977),
    outlineVariant: Color(0xFF453D32),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFF3EDE2),
    onInverseSurface: Color(0xFF221D17),
    inversePrimary: Color(0xFFB23A1E),
    surfaceTint: Color(0xFFFF9A78),
  );

  static ThemeData _base({
    required Brightness brightness,
    required ColorScheme scheme,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkSparkle.splashFactory,
    );

    final text = base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.7,
        height: 1.08,
        color: scheme.onSurface,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.18,
        color: scheme.onSurface,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.25,
        color: scheme.onSurface,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: scheme.onSurface,
      ),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(
        fontSize: 16,
        height: 1.45,
        color: scheme.onSurface,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        fontSize: 14.5,
        height: 1.45,
        color: scheme.onSurface,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        height: 1.3,
        color: scheme.onSurface,
      ),
      labelSmall: base.textTheme.labelSmall?.copyWith(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.7,
        height: 1.2,
        color: scheme.onSurfaceVariant,
      ),
    );

    return base.copyWith(
      textTheme: text,
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: text.labelLarge?.copyWith(color: scheme.onInverseSurface),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}

/// The five tactile ink accents a note can wear.
abstract final class AppAccents {
  static const List<({NoteAccent accent, String label, Color color})> all = [
    (
      accent: NoteAccent.persimmon,
      label: 'Persimmon',
      color: Color(0xFFD2603A)
    ),
    (accent: NoteAccent.moss, label: 'Moss', color: Color(0xFF5E8C61)),
    (accent: NoteAccent.ochre, label: 'Ochre', color: Color(0xFFC08A3E)),
    (accent: NoteAccent.slate, label: 'Slate', color: Color(0xFF5B7FA6)),
    (accent: NoteAccent.plum, label: 'Plum', color: Color(0xFF8E5E8C)),
  ];

  static Color of(NoteAccent accent) {
    for (final entry in all) {
      if (entry.accent == accent) return entry.color;
    }
    return all.first.color;
  }

  static String labelOf(NoteAccent accent) {
    for (final entry in all) {
      if (entry.accent == accent) return entry.label;
    }
    return all.first.label;
  }
}
