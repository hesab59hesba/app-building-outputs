import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RiwaqSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class RiwaqRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 20;
  static const double xl = 28;
}

class RiwaqPalette {
  const RiwaqPalette({
    required this.brightness,
    required this.ink,
    required this.inkDeep,
    required this.inkRaised,
    required this.gold,
    required this.goldBright,
    required this.goldTint,
    required this.onInk,
    required this.onInkMuted,
    required this.onInkLine,
    required this.fieldFill,
    required this.onField,
    required this.fieldHint,
    required this.positive,
    required this.positiveTint,
    required this.caution,
    required this.cautionTint,
    required this.danger,
    required this.dangerTint,
    required this.hairline,
    required this.shadow,
  });

  final Brightness brightness;
  final Color ink;
  final Color inkDeep;
  final Color inkRaised;
  final Color gold;
  final Color goldBright;
  final Color goldTint;
  final Color onInk;
  final Color onInkMuted;
  final Color onInkLine;
  final Color fieldFill;
  final Color onField;
  final Color fieldHint;
  final Color positive;
  final Color positiveTint;
  final Color caution;
  final Color cautionTint;
  final Color danger;
  final Color dangerTint;
  final Color hairline;
  final Color shadow;

  bool get isDark => brightness == Brightness.dark;

  LinearGradient get inkGradient => LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [inkRaised, ink, inkDeep],
        stops: const [0.0, 0.55, 1.0],
      );

  static const RiwaqPalette dark = RiwaqPalette(
    brightness: Brightness.dark,
    ink: Color(0xFF0C1A2E),
    inkDeep: Color(0xFF060E1A),
    inkRaised: Color(0xFF152840),
    gold: Color(0xFFD8B36A),
    goldBright: Color(0xFFF2D89A),
    goldTint: Color(0xFF2B2618),
    onInk: Color(0xFFF7F1E4),
    onInkMuted: Color(0xFFB4C0D2),
    onInkLine: Color(0xFF2D405B),
    fieldFill: Color(0xFFF7F1E4),
    onField: Color(0xFF122033),
    fieldHint: Color(0xFF5F6E82),
    positive: Color(0xFF7BD3A4),
    positiveTint: Color(0xFF14362B),
    caution: Color(0xFFE8C170),
    cautionTint: Color(0xFF3A2F16),
    danger: Color(0xFFFFB4AB),
    dangerTint: Color(0xFF481B1C),
    hairline: Color(0xFF2B3D57),
    shadow: Color(0xFF000000),
  );

  static const RiwaqPalette light = RiwaqPalette(
    brightness: Brightness.light,
    ink: Color(0xFF0C1A2E),
    inkDeep: Color(0xFF071120),
    inkRaised: Color(0xFF1A304D),
    gold: Color(0xFF8B6724),
    goldBright: Color(0xFFC39A4C),
    goldTint: Color(0xFFF1E4C6),
    onInk: Color(0xFFF7F1E4),
    onInkMuted: Color(0xFFC0CBD9),
    onInkLine: Color(0xFF355070),
    fieldFill: Color(0xFFF7F1E4),
    onField: Color(0xFF122033),
    fieldHint: Color(0xFF5F6E82),
    positive: Color(0xFF1F6B4A),
    positiveTint: Color(0xFFE1F2E8),
    caution: Color(0xFF7A5919),
    cautionTint: Color(0xFFF6EBCF),
    danger: Color(0xFFB3261E),
    dangerTint: Color(0xFFFBE7E3),
    hairline: Color(0xFFE2D8C5),
    shadow: Color(0xFF0C1A2E),
  );

  static RiwaqPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

class RiwaqTheme {
  static const Color _darkScaffold = Color(0xFF081322);
  static const Color _lightScaffold = Color(0xFFF7F2E8);

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFD8B36A),
      onPrimary: Color(0xFF1A1408),
      primaryContainer: Color(0xFF3A2F18),
      onPrimaryContainer: Color(0xFFF5DFAC),
      secondary: Color(0xFF9FB6C9),
      onSecondary: Color(0xFF0B1B2B),
      secondaryContainer: Color(0xFF22364D),
      onSecondaryContainer: Color(0xFFD7E5F0),
      tertiary: Color(0xFFD9B8A0),
      onTertiary: Color(0xFF33210F),
      tertiaryContainer: Color(0xFF4B3524),
      onTertiaryContainer: Color(0xFFF6DFCC),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: Color(0xFF0E1B2E),
      onSurface: Color(0xFFF5EEDF),
      onSurfaceVariant: Color(0xFFB6C0D0),
      surfaceContainerLowest: Color(0xFF071120),
      surfaceContainerLow: Color(0xFF0F1C2F),
      surfaceContainer: Color(0xFF142338),
      surfaceContainerHigh: Color(0xFF1B2C45),
      surfaceContainerHighest: Color(0xFF243751),
      outline: Color(0xFF7D8CA1),
      outlineVariant: Color(0xFF33455D),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFFF5EEDF),
      onInverseSurface: Color(0xFF1A2638),
      inversePrimary: Color(0xFF7A5919),
      surfaceTint: Colors.transparent,
    );
    return _build(scheme, RiwaqPalette.dark, _darkScaffold);
  }

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF8B6724),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFF3E3BE),
      onPrimaryContainer: Color(0xFF2B1F05),
      secondary: Color(0xFF3E5C76),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFD6E4F0),
      onSecondaryContainer: Color(0xFF102436),
      tertiary: Color(0xFF7A5A46),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFF6DFD0),
      onTertiaryContainer: Color(0xFF2D1A0D),
      error: Color(0xFFB3261E),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFF9DEDC),
      onErrorContainer: Color(0xFF410E0B),
      surface: Color(0xFFFFFDF8),
      onSurface: Color(0xFF102033),
      onSurfaceVariant: Color(0xFF4E5D70),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFFBF7EF),
      surfaceContainer: Color(0xFFF5EFE3),
      surfaceContainerHigh: Color(0xFFEFE8DA),
      surfaceContainerHighest: Color(0xFFE8E0D0),
      outline: Color(0xFF7B8798),
      outlineVariant: Color(0xFFD5CCBA),
      shadow: Color(0xFF0C1A2E),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFF102033),
      onInverseSurface: Color(0xFFF8F2E6),
      inversePrimary: Color(0xFFE4C57D),
      surfaceTint: Colors.transparent,
    );
    return _build(scheme, RiwaqPalette.light, _lightScaffold);
  }

  static ThemeData _build(
    ColorScheme scheme,
    RiwaqPalette palette,
    Color scaffold,
  ) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );

    TextStyle? style(
      TextStyle? source, {
      required double size,
      required FontWeight weight,
      required double height,
    }) {
      return source?.copyWith(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: 0,
      );
    }

    final textTheme = base.textTheme
        .copyWith(
          displayLarge: style(
            base.textTheme.displayLarge,
            size: 44,
            weight: FontWeight.w700,
            height: 1.18,
          ),
          displayMedium: style(
            base.textTheme.displayMedium,
            size: 38,
            weight: FontWeight.w700,
            height: 1.2,
          ),
          displaySmall: style(
            base.textTheme.displaySmall,
            size: 32,
            weight: FontWeight.w700,
            height: 1.22,
          ),
          headlineLarge: style(
            base.textTheme.headlineLarge,
            size: 28,
            weight: FontWeight.w700,
            height: 1.24,
          ),
          headlineMedium: style(
            base.textTheme.headlineMedium,
            size: 24,
            weight: FontWeight.w700,
            height: 1.26,
          ),
          headlineSmall: style(
            base.textTheme.headlineSmall,
            size: 21,
            weight: FontWeight.w700,
            height: 1.3,
          ),
          titleLarge: style(
            base.textTheme.titleLarge,
            size: 19,
            weight: FontWeight.w700,
            height: 1.3,
          ),
          titleMedium: style(
            base.textTheme.titleMedium,
            size: 16,
            weight: FontWeight.w600,
            height: 1.35,
          ),
          titleSmall: style(
            base.textTheme.titleSmall,
            size: 14,
            weight: FontWeight.w600,
            height: 1.35,
          ),
          bodyLarge: style(
            base.textTheme.bodyLarge,
            size: 16,
            weight: FontWeight.w400,
            height: 1.42,
          ),
          bodyMedium: style(
            base.textTheme.bodyMedium,
            size: 14,
            weight: FontWeight.w400,
            height: 1.42,
          ),
          bodySmall: style(
            base.textTheme.bodySmall,
            size: 12,
            weight: FontWeight.w400,
            height: 1.4,
          ),
          labelLarge: style(
            base.textTheme.labelLarge,
            size: 14,
            weight: FontWeight.w700,
            height: 1.3,
          ),
          labelMedium: style(
            base.textTheme.labelMedium,
            size: 12,
            weight: FontWeight.w600,
            height: 1.3,
          ),
          labelSmall: style(
            base.textTheme.labelSmall,
            size: 11,
            weight: FontWeight.w600,
            height: 1.3,
          ),
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    final buttonTextStyle = textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    );
    final rounded16 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    final rounded20 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(RiwaqRadius.lg),
    );

    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: textTheme.apply(
        bodyColor: palette.onInk,
        displayColor: palette.onInk,
      ),
      iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 22),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: scheme.onSurface, size: 22),
        actionsIconTheme: IconThemeData(color: scheme.onSurface, size: 22),
        systemOverlayStyle: palette.isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: rounded20,
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: textTheme.bodyLarge?.copyWith(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.78),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        floatingLabelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w600,
        ),
        errorStyle: textTheme.bodySmall?.copyWith(color: scheme.error),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.4),
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: buttonTextStyle,
          elevation: 0,
          shape: rounded16,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          textStyle: buttonTextStyle,
          side: BorderSide(color: scheme.outlineVariant, width: 1.2),
          shape: rounded16,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          textStyle: buttonTextStyle,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RiwaqRadius.md),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: scheme.onSurfaceVariant,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: palette.onInk,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 3,
        insetPadding: const EdgeInsets.all(16),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RiwaqRadius.xl),
        ),
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurface),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: palette.ink,
          borderRadius: BorderRadius.circular(RiwaqRadius.sm),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: palette.onInk),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      sliderTheme: SliderThemeData(
        activeTrackColor: palette.goldBright,
        inactiveTrackColor: palette.onInkLine,
        thumbColor: palette.goldBright,
        overlayColor: palette.goldBright.withValues(alpha: 0.18),
        trackHeight: 4,
        valueIndicatorColor: palette.ink,
        valueIndicatorTextStyle: textTheme.bodySmall?.copyWith(
          color: palette.onInk,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: 0.28),
        selectionHandleColor: scheme.primary,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onPrimary;
          }
          return scheme.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.outline;
        }),
      ),
    );
  }
}
