import 'package:flutter/material.dart';

/// Mishkat editorial token system: warm paper, deep teal ink, saffron accent.
class AppPalette {
  const AppPalette._();

  static const Color paper = Color(0xFFF7F3EC);
  static const Color card = Color(0xFFFFFDF8);
  static const Color ink = Color(0xFF1E1B16);
  static const Color inkSoft = Color(0xFF5C554A);
  static const Color teal = Color(0xFF1F5E52);
  static const Color tealDeep = Color(0xFF123F37);
  static const Color tealMist = Color(0xFFCFE8DF);
  static const Color saffron = Color(0xFFB86A2A);
  static const Color saffronSoft = Color(0xFFF7E2C8);
  static const Color cream = Color(0xFFFFF7E8);
  static const Color error = Color(0xFFB3261E);

  static const Color night = Color(0xFF12110F);
  static const Color nightCard = Color(0xFF1C1A16);
  static const Color nightRaised = Color(0xFF2A2721);
  static const Color nightInk = Color(0xFFF2EDE3);
  static const Color nightInkSoft = Color(0xFFC4BCAE);
  static const Color mint = Color(0xFF7FC8B4);
  static const Color mintDeep = Color(0xFF063730);
  static const Color amberNight = Color(0xFFE9A96B);
}

class AppSpace {
  const AppSpace._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppRadius {
  const AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 20;
  static const double xl = 28;
}

class AppTheme {
  const AppTheme._();

  static const double readerMinScale = 0.9;
  static const double readerMaxScale = 1.35;
  static const double readerDefaultScale = 1.0;

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppPalette.teal,
      onPrimary: Colors.white,
      primaryContainer: AppPalette.tealMist,
      onPrimaryContainer: Color(0xFF0B3B32),
      secondary: AppPalette.saffron,
      onSecondary: Colors.white,
      secondaryContainer: AppPalette.saffronSoft,
      onSecondaryContainer: Color(0xFF4A2A08),
      tertiary: Color(0xFF3F6B7A),
      onTertiary: Colors.white,
      error: AppPalette.error,
      onError: Colors.white,
      errorContainer: Color(0xFFF9DEDC),
      onErrorContainer: Color(0xFF410E0B),
      surface: AppPalette.card,
      onSurface: AppPalette.ink,
      surfaceContainerHighest: Color(0xFFEDE6DA),
      onSurfaceVariant: AppPalette.inkSoft,
      outline: Color(0xFF8A8175),
      outlineVariant: Color(0xFFDDD5C8),
      shadow: Color(0xFF1E1B16),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFF322F29),
      onInverseSurface: Color(0xFFF6F1E7),
      inversePrimary: AppPalette.mint,
    );
    return _build(
      scheme: scheme,
      scaffold: AppPalette.paper,
      onSurface: AppPalette.ink,
      onSurfaceSoft: AppPalette.inkSoft,
      primary: AppPalette.teal,
      secondary: AppPalette.saffron,
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppPalette.mint,
      onPrimary: AppPalette.mintDeep,
      primaryContainer: Color(0xFF1D4B41),
      onPrimaryContainer: AppPalette.tealMist,
      secondary: AppPalette.amberNight,
      onSecondary: Color(0xFF3B2408),
      secondaryContainer: Color(0xFF4A2A08),
      onSecondaryContainer: Color(0xFFF7E2C8),
      tertiary: Color(0xFF9BC6D4),
      onTertiary: Color(0xFF103640),
      error: Color(0xFFF2B8B5),
      onError: Color(0xFF601410),
      errorContainer: Color(0xFF8C1D18),
      onErrorContainer: Color(0xFFF9DEDC),
      surface: AppPalette.nightCard,
      onSurface: AppPalette.nightInk,
      surfaceContainerHighest: AppPalette.nightRaised,
      onSurfaceVariant: AppPalette.nightInkSoft,
      outline: Color(0xFF8F887B),
      outlineVariant: Color(0xFF3A362E),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFFF2EDE3),
      onInverseSurface: Color(0xFF322F29),
      inversePrimary: AppPalette.teal,
    );
    return _build(
      scheme: scheme,
      scaffold: AppPalette.night,
      onSurface: AppPalette.nightInk,
      onSurfaceSoft: AppPalette.nightInkSoft,
      primary: AppPalette.mint,
      secondary: AppPalette.amberNight,
    );
  }

  static ThemeData _build({
    required ColorScheme scheme,
    required Color scaffold,
    required Color onSurface,
    required Color onSurfaceSoft,
    required Color primary,
    required Color secondary,
  }) {
    final textTheme = TextTheme(
      displayLarge: TextStyle(
        fontSize: 34,
        height: 1.25,
        fontWeight: FontWeight.w800,
        color: onSurface,
        letterSpacing: -0.4,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        height: 1.3,
        fontWeight: FontWeight.w800,
        color: onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 25,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        height: 1.32,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        height: 1.35,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.4,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        height: 1.35,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 17,
        height: 1.55,
        fontWeight: FontWeight.w400,
        color: onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 15,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: 13,
        height: 1.4,
        fontWeight: FontWeight.w400,
        color: onSurfaceSoft,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        height: 1.25,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: onSurfaceSoft,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: onSurfaceSoft,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        surfaceTintColor: Colors.transparent,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        selectedColor: scheme.primaryContainer,
        disabledColor: scheme.surfaceContainerHighest,
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(100),
        ),
        showCheckmark: true,
        checkmarkColor: scheme.onPrimaryContainer,
        labelStyle: textTheme.labelLarge,
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onPrimaryContainer,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    );
  }
}
