import 'package:flutter/material.dart';

class AppPalette {
  static const Color accent = Color(0xFF2F6F68);
  static const Color lightBackground = Color(0xFFFAF8F4);
  static const Color darkBackground = Color(0xFF131211);
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ColorScheme _scheme(Brightness brightness) {
    if (brightness == Brightness.light) {
      return ColorScheme.fromSeed(
        seedColor: AppPalette.accent,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppPalette.accent,
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFD9EBE6),
        onPrimaryContainer: const Color(0xFF113B35),
        secondary: const Color(0xFF6F6A63),
        onSecondary: Colors.white,
        secondaryContainer: const Color(0xFFEDE8E0),
        onSecondaryContainer: const Color(0xFF2A2622),
        tertiary: const Color(0xFF6F6A63),
        onTertiary: Colors.white,
        tertiaryContainer: const Color(0xFFEDE8E0),
        onTertiaryContainer: const Color(0xFF2A2622),
        error: const Color(0xFF9B4A3E),
        onError: Colors.white,
        errorContainer: const Color(0xFFF6E3DF),
        onErrorContainer: const Color(0xFF40201B),
        surface: const Color(0xFFFFFFFF),
        onSurface: const Color(0xFF1F1D1A),
        onSurfaceVariant: const Color(0xFF6F6A63),
        surfaceContainerLowest: const Color(0xFFFFFFFF),
        surfaceContainerLow: const Color(0xFFF7F4EF),
        surfaceContainer: const Color(0xFFF3F0EA),
        surfaceContainerHigh: const Color(0xFFEDE9E2),
        surfaceContainerHighest: const Color(0xFFE7E3DC),
        outline: const Color(0xFFD2CCC2),
        outlineVariant: const Color(0xFFE7E2DA),
        shadow: const Color(0xFF000000),
        scrim: const Color(0xFF000000),
        inverseSurface: const Color(0xFF2E2C29),
        onInverseSurface: const Color(0xFFF5F1EB),
        inversePrimary: const Color(0xFF9BC8C0),
        surfaceTint: Colors.transparent,
      );
    }
    return ColorScheme.fromSeed(
      seedColor: AppPalette.accent,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF8FC7BE),
      onPrimary: const Color(0xFF0F3833),
      primaryContainer: const Color(0xFF244B45),
      onPrimaryContainer: const Color(0xFFD3ECE6),
      secondary: const Color(0xFFC9C3BA),
      onSecondary: const Color(0xFF322F2A),
      secondaryContainer: const Color(0xFF3A3732),
      onSecondaryContainer: const Color(0xFFE9E4DC),
      tertiary: const Color(0xFFC9C3BA),
      onTertiary: const Color(0xFF322F2A),
      tertiaryContainer: const Color(0xFF3A3732),
      onTertiaryContainer: const Color(0xFFE9E4DC),
      error: const Color(0xFFD99A90),
      onError: const Color(0xFF3F1510),
      errorContainer: const Color(0xFF5A2620),
      onErrorContainer: const Color(0xFFF7DDD8),
      surface: const Color(0xFF1D1C1A),
      onSurface: const Color(0xFFF1EDE7),
      onSurfaceVariant: const Color(0xFFB4AEA5),
      surfaceContainerLowest: const Color(0xFF141312),
      surfaceContainerLow: const Color(0xFF201F1D),
      surfaceContainer: const Color(0xFF242321),
      surfaceContainerHigh: const Color(0xFF2B2926),
      surfaceContainerHighest: const Color(0xFF34322E),
      outline: const Color(0xFF6A655E),
      outlineVariant: const Color(0xFF35322E),
      shadow: const Color(0xFF000000),
      scrim: const Color(0xFF000000),
      inverseSurface: const Color(0xFFF1EDE7),
      onInverseSurface: const Color(0xFF2E2C29),
      inversePrimary: AppPalette.accent,
      surfaceTint: Colors.transparent,
    );
  }

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = _scheme(brightness);
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
    );
    final t = base.textTheme;
    final textTheme = t.copyWith(
      headlineLarge: t.headlineLarge?.copyWith(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.5,
      ),
      headlineMedium: t.headlineMedium?.copyWith(
        fontSize: 30,
        fontWeight: FontWeight.w600,
        height: 1.3,
      ),
      headlineSmall: t.headlineSmall?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      titleLarge: t.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      titleMedium: t.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      titleSmall: t.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      bodyLarge: t.bodyLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.55,
      ),
      bodyMedium: t.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.6,
      ),
      bodySmall: t.bodySmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.55,
      ),
      labelLarge: t.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: 0,
      ),
      labelMedium: t.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.35,
        letterSpacing: 0,
      ),
      labelSmall: t.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.35,
        letterSpacing: 0,
      ),
    );

    OutlineInputBorder outline(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      scaffoldBackgroundColor:
          isDark ? AppPalette.darkBackground : AppPalette.lightBackground,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        hintStyle: TextStyle(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w400,
        ),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant, fontSize: 14),
        floatingLabelStyle: TextStyle(
          color: scheme.primary,
          fontWeight: FontWeight.w600,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: outline(scheme.outlineVariant),
        enabledBorder: outline(scheme.outlineVariant),
        focusedBorder: outline(scheme.primary, 1.4),
        errorBorder: outline(scheme.error, 1.2),
        focusedErrorBorder: outline(scheme.error, 1.4),
        errorMaxLines: 2,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: textTheme.labelLarge,
          elevation: 0,
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: textTheme.labelLarge,
          foregroundColor: scheme.primary,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: scheme.onSurfaceVariant,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        modalBackgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        extendedTextStyle: textTheme.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHigh,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: 0.22),
        selectionHandleColor: scheme.primary,
      ),
    );
  }
}
