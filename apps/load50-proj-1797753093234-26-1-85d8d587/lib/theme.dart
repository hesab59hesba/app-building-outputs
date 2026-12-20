import 'package:flutter/material.dart';

const Color _seedColor = Color(0xFF2F6D5B);

const List<Color> habitPalette = [
  Color(0xFF2F7D5B),
  Color(0xFF2C7A8C),
  Color(0xFF6E5AA8),
  Color(0xFFB0603F),
  Color(0xFF3F6EA8),
  Color(0xFF96722A),
];

Color habitColor(int index) => habitPalette[index % habitPalette.length];

extension HabitScheme on ColorScheme {
  bool get _isLight => brightness == Brightness.light;

  Color get success =>
      _isLight ? const Color(0xFF2E6B45) : const Color(0xFF9ED9B4);
  Color get onSuccess => _isLight ? Colors.white : const Color(0xFF0C2A18);
  Color get successContainer =>
      _isLight ? const Color(0xFFD6EFDE) : const Color(0xFF1E3E2B);
  Color get onSuccessContainer =>
      _isLight ? const Color(0xFF11331F) : const Color(0xFFD6EFDE);
  Color get successOutline =>
      _isLight ? const Color(0xFF9CC9AB) : const Color(0xFF3D6B4F);
}

ThemeData buildLightTheme() => _themeFor(
      ColorScheme.fromSeed(
        seedColor: _seedColor,
        brightness: Brightness.light,
      ),
    );

ThemeData buildDarkTheme() => _themeFor(
      ColorScheme.fromSeed(
        seedColor: _seedColor,
        brightness: Brightness.dark,
      ),
    );

ThemeData _themeFor(ColorScheme scheme) {
  final fieldRadius = BorderRadius.circular(14);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 3,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.secondaryContainer,
      elevation: 0,
      height: 72,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: scheme.onSurfaceVariant.withValues(alpha: 0.4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      border: OutlineInputBorder(
        borderRadius: fieldRadius,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: fieldRadius,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: fieldRadius,
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: fieldRadius),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: fieldRadius),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: fieldRadius),
    ),
  );
}
