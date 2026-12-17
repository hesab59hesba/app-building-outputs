import 'package:flutter/material.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surfaceAlt,
    required this.border,
    required this.muted,
    required this.accent,
    required this.accentSoft,
    required this.success,
    required this.warning,
    required this.codeBackground,
    required this.codeText,
    required this.codeMuted,
    required this.codeKeyword,
    required this.codeString,
    required this.codeNumber,
    required this.codeComment,
    required this.shadow,
  });

  final Color background;
  final Color surfaceAlt;
  final Color border;
  final Color muted;
  final Color accent;
  final Color accentSoft;
  final Color success;
  final Color warning;
  final Color codeBackground;
  final Color codeText;
  final Color codeMuted;
  final Color codeKeyword;
  final Color codeString;
  final Color codeNumber;
  final Color codeComment;
  final Color shadow;

  @override
  AppPalette copyWith({
    Color? background,
    Color? surfaceAlt,
    Color? border,
    Color? muted,
    Color? accent,
    Color? accentSoft,
    Color? success,
    Color? warning,
    Color? codeBackground,
    Color? codeText,
    Color? codeMuted,
    Color? codeKeyword,
    Color? codeString,
    Color? codeNumber,
    Color? codeComment,
    Color? shadow,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      border: border ?? this.border,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      codeBackground: codeBackground ?? this.codeBackground,
      codeText: codeText ?? this.codeText,
      codeMuted: codeMuted ?? this.codeMuted,
      codeKeyword: codeKeyword ?? this.codeKeyword,
      codeString: codeString ?? this.codeString,
      codeNumber: codeNumber ?? this.codeNumber,
      codeComment: codeComment ?? this.codeComment,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) {
      return this;
    }
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      codeBackground: Color.lerp(codeBackground, other.codeBackground, t)!,
      codeText: Color.lerp(codeText, other.codeText, t)!,
      codeMuted: Color.lerp(codeMuted, other.codeMuted, t)!,
      codeKeyword: Color.lerp(codeKeyword, other.codeKeyword, t)!,
      codeString: Color.lerp(codeString, other.codeString, t)!,
      codeNumber: Color.lerp(codeNumber, other.codeNumber, t)!,
      codeComment: Color.lerp(codeComment, other.codeComment, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;

  bool get reduceMotion => MediaQuery.maybeOf(this)?.disableAnimations ?? false;

  Duration motion(Duration duration) => reduceMotion ? Duration.zero : duration;
}

class AppTheme {
  static const Color featuredStart = Color(0xFF23594B);
  static const Color featuredEnd = Color(0xFF102F27);
  static const Color featuredText = Color(0xFFFFFCF5);
  static const Color featuredMuted = Color(0xFFC5D8D0);
  static const Color featuredAccent = Color(0xFFF2A17E);

  static const AppPalette _lightPalette = AppPalette(
    background: Color(0xFFF5F0E6),
    surfaceAlt: Color(0xFFEDE6D9),
    border: Color(0xFFDCD3C4),
    muted: Color(0xFF666156),
    accent: Color(0xFFB84A2A),
    accentSoft: Color(0xFFF3D7CC),
    success: Color(0xFF2F7D5B),
    warning: Color(0xFF9A650F),
    codeBackground: Color(0xFF17201C),
    codeText: Color(0xFFEDE8DC),
    codeMuted: Color(0xFF8E9A90),
    codeKeyword: Color(0xFF9AD9BE),
    codeString: Color(0xFFF4B183),
    codeNumber: Color(0xFFE7C96B),
    codeComment: Color(0xFF7F8C82),
    shadow: Color(0xFF1B1D18),
  );

  static const AppPalette _darkPalette = AppPalette(
    background: Color(0xFF111411),
    surfaceAlt: Color(0xFF252A24),
    border: Color(0xFF343A32),
    muted: Color(0xFFB3AEA2),
    accent: Color(0xFFFFA17A),
    accentSoft: Color(0xFF4A2B20),
    success: Color(0xFF7FD3A7),
    warning: Color(0xFFEBC26A),
    codeBackground: Color(0xFF0B0D0B),
    codeText: Color(0xFFEEE9DD),
    codeMuted: Color(0xFF7C887D),
    codeKeyword: Color(0xFF9AD9BE),
    codeString: Color(0xFFF4B183),
    codeNumber: Color(0xFFE7C96B),
    codeComment: Color(0xFF6D7A70),
    shadow: Color(0xFF000000),
  );

  static ThemeData light() {
    return _build(
      brightness: Brightness.light,
      palette: _lightPalette,
      scheme: _lightScheme(),
    );
  }

  static ThemeData dark() {
    return _build(
      brightness: Brightness.dark,
      palette: _darkPalette,
      scheme: _darkScheme(),
    );
  }

  static ColorScheme _lightScheme() {
    return ColorScheme.fromSeed(
      seedColor: const Color(0xFF1F5548),
      brightness: Brightness.light,
    ).copyWith(
      primary: const Color(0xFF1F5548),
      onPrimary: const Color(0xFFFFFCF5),
      primaryContainer: const Color(0xFFD6E8E0),
      onPrimaryContainer: const Color(0xFF0A2C24),
      secondary: const Color(0xFFB84A2A),
      onSecondary: const Color(0xFFFFF9F4),
      secondaryContainer: const Color(0xFFF4D8CC),
      onSecondaryContainer: const Color(0xFF4A1C0E),
      surface: const Color(0xFFFFFDF8),
      onSurface: const Color(0xFF1B1D18),
      onSurfaceVariant: const Color(0xFF615C51),
      outline: const Color(0xFF857C6E),
      outlineVariant: const Color(0xFFDCD3C4),
      surfaceContainerHighest: const Color(0xFFEDE6D9),
      error: const Color(0xFFB33A3A),
      onError: Colors.white,
      errorContainer: const Color(0xFFF9DAD8),
      onErrorContainer: const Color(0xFF410002),
      inverseSurface: const Color(0xFF2B2E28),
      onInverseSurface: const Color(0xFFF5F0E6),
      inversePrimary: const Color(0xFF8AD2B7),
      shadow: Colors.black,
      scrim: Colors.black,
    );
  }

  static ColorScheme _darkScheme() {
    return ColorScheme.fromSeed(
      seedColor: const Color(0xFF8AD2B7),
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF8AD2B7),
      onPrimary: const Color(0xFF0E2E25),
      primaryContainer: const Color(0xFF214A3F),
      onPrimaryContainer: const Color(0xFFC9EBDD),
      secondary: const Color(0xFFFFA17A),
      onSecondary: const Color(0xFF4B1C0B),
      secondaryContainer: const Color(0xFF5D2C1B),
      onSecondaryContainer: const Color(0xFFFFD9C8),
      surface: const Color(0xFF1B1F1B),
      onSurface: const Color(0xFFF2EEE4),
      onSurfaceVariant: const Color(0xFFB8B3A6),
      outline: const Color(0xFF8D8779),
      outlineVariant: const Color(0xFF3A4038),
      surfaceContainerHighest: const Color(0xFF252A24),
      error: const Color(0xFFFF8C82),
      onError: const Color(0xFF4A0505),
      errorContainer: const Color(0xFF6B1E1E),
      onErrorContainer: const Color(0xFFFFDAD6),
      inverseSurface: const Color(0xFFF2EEE4),
      onInverseSurface: const Color(0xFF1B1F1B),
      inversePrimary: const Color(0xFF1F5548),
      shadow: Colors.black,
      scrim: Colors.black,
    );
  }

  static ThemeData _build({
    required Brightness brightness,
    required AppPalette palette,
    required ColorScheme scheme,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      extensions: [palette],
      visualDensity: VisualDensity.standard,
    );

    final textTheme = base.textTheme
        .copyWith(
          displaySmall: const TextStyle(
            fontSize: 34,
            height: 1.18,
            fontWeight: FontWeight.w800,
            letterSpacing: 0,
          ),
          headlineMedium: const TextStyle(
            fontSize: 26,
            height: 1.25,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
          headlineSmall: const TextStyle(
            fontSize: 22,
            height: 1.3,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
          titleLarge: const TextStyle(
            fontSize: 20,
            height: 1.3,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
          titleMedium: const TextStyle(
            fontSize: 16,
            height: 1.35,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
          bodyLarge: const TextStyle(
            fontSize: 16,
            height: 1.45,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
          ),
          bodyMedium: const TextStyle(
            fontSize: 14,
            height: 1.45,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
          ),
          bodySmall: const TextStyle(
            fontSize: 12,
            height: 1.4,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
          ),
          labelLarge: const TextStyle(
            fontSize: 14,
            height: 1.2,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
          labelMedium: const TextStyle(
            fontSize: 12,
            height: 1.2,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
          labelSmall: const TextStyle(
            fontSize: 11,
            height: 1.2,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
          ),
        )
        .apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        );

    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      appBarTheme: AppBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge,
      ),
      iconTheme: IconThemeData(
        color: scheme.onSurfaceVariant,
        size: 22,
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: palette.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          iconSize: 22,
          foregroundColor: scheme.onSurfaceVariant,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surface,
        hintStyle: textTheme.bodyMedium?.copyWith(color: palette.muted),
        labelStyle: textTheme.labelLarge?.copyWith(color: palette.muted),
        errorStyle: textTheme.bodySmall?.copyWith(color: scheme.error),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
        prefixIconColor: palette.muted,
        suffixIconColor: palette.muted,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        disabledColor: palette.surfaceAlt,
        labelStyle: textTheme.labelLarge!,
        secondaryLabelStyle:
            textTheme.labelLarge!.copyWith(color: scheme.onPrimary),
        side: BorderSide(color: palette.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        showCheckmark: true,
        checkmarkColor: scheme.onPrimary,
        elevation: 0,
        pressElevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle:
            textTheme.bodyMedium?.copyWith(color: scheme.onInverseSurface),
        actionTextColor: scheme.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 2,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        modalBackgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        elevation: 0,
        showDragHandle: false,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : palette.muted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? scheme.primary
              : palette.surfaceAlt;
        }),
        trackOutlineColor: WidgetStateProperty.all(palette.border),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: palette.surfaceAlt,
        circularTrackColor: palette.surfaceAlt,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: 0.22),
        selectionHandleColor: scheme.primary,
      ),
      splashColor: scheme.primary.withValues(alpha: 0.08),
      highlightColor: scheme.primary.withValues(alpha: 0.04),
      shadowColor: palette.shadow.withValues(alpha: 0.18),
    );
  }

  static TextStyle codeStyle(
    BuildContext context, {
    double fontSize = 13,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: 'monospace',
      fontFamilyFallback: const ['Menlo', 'Courier New', 'Courier'],
      fontSize: fontSize,
      height: 1.55,
      color: color ?? context.palette.codeText,
      letterSpacing: 0,
    );
  }
}
