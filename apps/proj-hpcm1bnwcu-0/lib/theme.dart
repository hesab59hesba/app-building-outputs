import 'package:flutter/material.dart';

@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.cardBorder,
    required this.heroStart,
    required this.heroEnd,
    required this.heroBorder,
    required this.heroShadow,
    required this.onHero,
    required this.onHeroMuted,
    required this.heroTrack,
    required this.heroBarStart,
    required this.heroBarEnd,
    required this.heroBarOver,
    required this.pillOnTrackBg,
    required this.pillOnTrackFg,
    required this.pillAheadBg,
    required this.pillAheadFg,
    required this.pillOverBg,
    required this.pillOverFg,
  });

  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color cardBorder;
  final Color heroStart;
  final Color heroEnd;
  final Color heroBorder;
  final Color heroShadow;
  final Color onHero;
  final Color onHeroMuted;
  final Color heroTrack;
  final Color heroBarStart;
  final Color heroBarEnd;
  final Color heroBarOver;
  final Color pillOnTrackBg;
  final Color pillOnTrackFg;
  final Color pillAheadBg;
  final Color pillAheadFg;
  final Color pillOverBg;
  final Color pillOverFg;

  static const AppTokens light = AppTokens(
    success: Color(0xFF1C7556),
    successContainer: Color(0xFFD5EFE1),
    onSuccessContainer: Color(0xFF06382A),
    warning: Color(0xFF8A5A00),
    warningContainer: Color(0xFFFBE7C2),
    onWarningContainer: Color(0xFF3D2700),
    cardBorder: Color(0xFFE7E0D1),
    heroStart: Color(0xFF125F49),
    heroEnd: Color(0xFF0A3A2C),
    heroBorder: Color(0xFF1F6E57),
    heroShadow: Color(0x4D0A3A2C),
    onHero: Color(0xFFFBF6EA),
    onHeroMuted: Color(0xFFC7DED3),
    heroTrack: Color(0xFF08281E),
    heroBarStart: Color(0xFF8FE5C2),
    heroBarEnd: Color(0xFFF4C27D),
    heroBarOver: Color(0xFFFFB4A8),
    pillOnTrackBg: Color(0xFFBCEED8),
    pillOnTrackFg: Color(0xFF063327),
    pillAheadBg: Color(0xFFF8D39B),
    pillAheadFg: Color(0xFF4A2B05),
    pillOverBg: Color(0xFFFFD0C8),
    pillOverFg: Color(0xFF5A0F0A),
  );

  static const AppTokens dark = AppTokens(
    success: Color(0xFF7EDBB3),
    successContainer: Color(0xFF123D2D),
    onSuccessContainer: Color(0xFFB8F2D7),
    warning: Color(0xFFF2C26F),
    warningContainer: Color(0xFF4A360E),
    onWarningContainer: Color(0xFFFFE2AC),
    cardBorder: Color(0xFF2A342F),
    heroStart: Color(0xFF17382C),
    heroEnd: Color(0xFF0F261E),
    heroBorder: Color(0xFF2B5445),
    heroShadow: Color(0x66000000),
    onHero: Color(0xFFF1F6F0),
    onHeroMuted: Color(0xFFA9C9BB),
    heroTrack: Color(0xFF0A1B15),
    heroBarStart: Color(0xFF8FE5C2),
    heroBarEnd: Color(0xFFF4C27D),
    heroBarOver: Color(0xFFFFB4A8),
    pillOnTrackBg: Color(0xFFBCEED8),
    pillOnTrackFg: Color(0xFF063327),
    pillAheadBg: Color(0xFFF8D39B),
    pillAheadFg: Color(0xFF4A2B05),
    pillOverBg: Color(0xFFFFD0C8),
    pillOverFg: Color(0xFF5A0F0A),
  );

  @override
  AppTokens copyWith({
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? cardBorder,
    Color? heroStart,
    Color? heroEnd,
    Color? heroBorder,
    Color? heroShadow,
    Color? onHero,
    Color? onHeroMuted,
    Color? heroTrack,
    Color? heroBarStart,
    Color? heroBarEnd,
    Color? heroBarOver,
    Color? pillOnTrackBg,
    Color? pillOnTrackFg,
    Color? pillAheadBg,
    Color? pillAheadFg,
    Color? pillOverBg,
    Color? pillOverFg,
  }) {
    return AppTokens(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      cardBorder: cardBorder ?? this.cardBorder,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      heroBorder: heroBorder ?? this.heroBorder,
      heroShadow: heroShadow ?? this.heroShadow,
      onHero: onHero ?? this.onHero,
      onHeroMuted: onHeroMuted ?? this.onHeroMuted,
      heroTrack: heroTrack ?? this.heroTrack,
      heroBarStart: heroBarStart ?? this.heroBarStart,
      heroBarEnd: heroBarEnd ?? this.heroBarEnd,
      heroBarOver: heroBarOver ?? this.heroBarOver,
      pillOnTrackBg: pillOnTrackBg ?? this.pillOnTrackBg,
      pillOnTrackFg: pillOnTrackFg ?? this.pillOnTrackFg,
      pillAheadBg: pillAheadBg ?? this.pillAheadBg,
      pillAheadFg: pillAheadFg ?? this.pillAheadFg,
      pillOverBg: pillOverBg ?? this.pillOverBg,
      pillOverFg: pillOverFg ?? this.pillOverFg,
    );
  }

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppTokens(
      success: mix(success, other.success),
      successContainer: mix(successContainer, other.successContainer),
      onSuccessContainer: mix(onSuccessContainer, other.onSuccessContainer),
      warning: mix(warning, other.warning),
      warningContainer: mix(warningContainer, other.warningContainer),
      onWarningContainer: mix(onWarningContainer, other.onWarningContainer),
      cardBorder: mix(cardBorder, other.cardBorder),
      heroStart: mix(heroStart, other.heroStart),
      heroEnd: mix(heroEnd, other.heroEnd),
      heroBorder: mix(heroBorder, other.heroBorder),
      heroShadow: mix(heroShadow, other.heroShadow),
      onHero: mix(onHero, other.onHero),
      onHeroMuted: mix(onHeroMuted, other.onHeroMuted),
      heroTrack: mix(heroTrack, other.heroTrack),
      heroBarStart: mix(heroBarStart, other.heroBarStart),
      heroBarEnd: mix(heroBarEnd, other.heroBarEnd),
      heroBarOver: mix(heroBarOver, other.heroBarOver),
      pillOnTrackBg: mix(pillOnTrackBg, other.pillOnTrackBg),
      pillOnTrackFg: mix(pillOnTrackFg, other.pillOnTrackFg),
      pillAheadBg: mix(pillAheadBg, other.pillAheadBg),
      pillAheadFg: mix(pillAheadFg, other.pillAheadFg),
      pillOverBg: mix(pillOverBg, other.pillOverBg),
      pillOverFg: mix(pillOverFg, other.pillOverFg),
    );
  }
}

extension AppThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;

  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;

  bool get reducedMotion => MediaQuery.disableAnimationsOf(this);
}

const ColorScheme _lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF0E5A43),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFD2EBDF),
  onPrimaryContainer: Color(0xFF063327),
  secondary: Color(0xFF9A5A22),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFF7E2CC),
  onSecondaryContainer: Color(0xFF402404),
  tertiary: Color(0xFF3D6170),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFC7E3EE),
  onTertiaryContainer: Color(0xFF102C36),
  error: Color(0xFFB3261E),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFF9DEDC),
  onErrorContainer: Color(0xFF410E0B),
  surface: Color(0xFFFFFDF7),
  onSurface: Color(0xFF1B1A16),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFFAF6EE),
  surfaceContainer: Color(0xFFF2EDE2),
  surfaceContainerHigh: Color(0xFFEBE5D8),
  surfaceContainerHighest: Color(0xFFE3DCCE),
  onSurfaceVariant: Color(0xFF5C594F),
  outline: Color(0xFF8D8879),
  outlineVariant: Color(0xFFD9D2C2),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFF30312B),
  onInverseSurface: Color(0xFFF3F1E9),
  inversePrimary: Color(0xFF8AD8B9),
  surfaceTint: Color(0xFF0E5A43),
);

const ColorScheme _darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF8BD8B9),
  onPrimary: Color(0xFF003828),
  primaryContainer: Color(0xFF0E4B39),
  onPrimaryContainer: Color(0xFFADEED6),
  secondary: Color(0xFFF0B27A),
  onSecondary: Color(0xFF4A2808),
  secondaryContainer: Color(0xFF5C3A1D),
  onSecondaryContainer: Color(0xFFFFDDBF),
  tertiary: Color(0xFFA6CCDA),
  onTertiary: Color(0xFF0B3440),
  tertiaryContainer: Color(0xFF274B57),
  onTertiaryContainer: Color(0xFFC4E7F3),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF93000A),
  onErrorContainer: Color(0xFFFFDAD6),
  surface: Color(0xFF151B18),
  onSurface: Color(0xFFE7ECE6),
  surfaceContainerLowest: Color(0xFF0A0F0D),
  surfaceContainerLow: Color(0xFF1A211D),
  surfaceContainer: Color(0xFF1F2723),
  surfaceContainerHigh: Color(0xFF29322D),
  surfaceContainerHighest: Color(0xFF333D38),
  onSurfaceVariant: Color(0xFFA9B5AD),
  outline: Color(0xFF87948C),
  outlineVariant: Color(0xFF3A4640),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFFE7ECE6),
  onInverseSurface: Color(0xFF2B322E),
  inversePrimary: Color(0xFF0E5A43),
  surfaceTint: Color(0xFF8BD8B9),
);

TextStyle _style(
  double size,
  FontWeight weight,
  double height,
  Color color,
) {
  return TextStyle(
    fontSize: size,
    fontWeight: weight,
    height: height,
    color: color,
    letterSpacing: 0,
    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
  );
}

TextTheme _textTheme(ColorScheme scheme) {
  final onSurface = scheme.onSurface;
  final muted = scheme.onSurfaceVariant;
  return TextTheme(
    displayLarge: _style(42, FontWeight.w800, 1.15, onSurface),
    displayMedium: _style(34, FontWeight.w800, 1.2, onSurface),
    displaySmall: _style(28, FontWeight.w800, 1.25, onSurface),
    headlineLarge: _style(28, FontWeight.w800, 1.25, onSurface),
    headlineMedium: _style(24, FontWeight.w800, 1.3, onSurface),
    headlineSmall: _style(22, FontWeight.w700, 1.3, onSurface),
    titleLarge: _style(20, FontWeight.w700, 1.3, onSurface),
    titleMedium: _style(16, FontWeight.w700, 1.35, onSurface),
    titleSmall: _style(14.5, FontWeight.w700, 1.35, onSurface),
    bodyLarge: _style(16, FontWeight.w500, 1.45, onSurface),
    bodyMedium: _style(14.5, FontWeight.w500, 1.45, onSurface),
    bodySmall: _style(12.5, FontWeight.w500, 1.4, muted),
    labelLarge: _style(15, FontWeight.w700, 1.25, onSurface),
    labelMedium: _style(13, FontWeight.w600, 1.3, muted),
    labelSmall: _style(11.5, FontWeight.w600, 1.3, muted),
  );
}

ThemeData _buildTheme({
  required Brightness brightness,
  required ColorScheme scheme,
  required AppTokens tokens,
  required Color scaffold,
}) {
  final textTheme = _textTheme(scheme);
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scaffold,
    textTheme: textTheme,
  );

  final rounded20 = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20),
  );

  return base.copyWith(
    extensions: <ThemeExtension<dynamic>>[tokens],
    textTheme: textTheme,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: scheme.onSurface,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
      iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: tokens.cardBorder),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.7),
      thickness: 1,
      space: 1,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
        disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: _style(16, FontWeight.w800, 1.25, scheme.onPrimary),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        foregroundColor: scheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: _style(14, FontWeight.w700, 1.3, scheme.primary),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: scheme.onSurface,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surfaceContainer,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: _style(14.5, FontWeight.w500, 1.4, scheme.onSurfaceVariant),
      prefixIconColor: scheme.onSurfaceVariant,
      suffixStyle: _style(14, FontWeight.w600, 1.3, scheme.onSurfaceVariant),
      errorStyle: _style(12.5, FontWeight.w600, 1.35, scheme.error),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.7),
        ),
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
    chipTheme: ChipThemeData(
      backgroundColor: scheme.surfaceContainer,
      selectedColor: scheme.primaryContainer,
      disabledColor: scheme.surfaceContainer,
      checkmarkColor: scheme.onPrimaryContainer,
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.8)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      showCheckmark: true,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      labelStyle: _style(13, FontWeight.w600, 1.25, scheme.onSurface),
      secondaryLabelStyle: _style(13, FontWeight.w800, 1.25, scheme.onPrimaryContainer),
      iconTheme: IconThemeData(size: 18, color: scheme.onSurfaceVariant),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titleTextStyle: textTheme.titleLarge,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: scheme.surface,
      elevation: 3,
      modalElevation: 3,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      elevation: 2,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentTextStyle: _style(14, FontWeight.w600, 1.35, scheme.onInverseSurface),
      actionTextColor: scheme.inversePrimary,
      showCloseIcon: false,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      headerBackgroundColor: scheme.primaryContainer,
      headerForegroundColor: scheme.onPrimaryContainer,
      dayStyle: _style(14, FontWeight.w600, 1.2, scheme.onSurface),
      cancelButtonStyle: TextButton.styleFrom(
        foregroundColor: scheme.onSurfaceVariant,
      ),
      confirmButtonStyle: TextButton.styleFrom(foregroundColor: scheme.primary),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.surfaceContainerHighest,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: scheme.onSurfaceVariant,
      textColor: scheme.onSurface,
      shape: rounded20,
    ),
  );
}

ThemeData buildLightTheme() {
  return _buildTheme(
    brightness: Brightness.light,
    scheme: _lightScheme,
    tokens: AppTokens.light,
    scaffold: const Color(0xFFF4F0E6),
  );
}

ThemeData buildDarkTheme() {
  return _buildTheme(
    brightness: Brightness.dark,
    scheme: _darkScheme,
    tokens: AppTokens.dark,
    scaffold: const Color(0xFF0C1210),
  );
}
