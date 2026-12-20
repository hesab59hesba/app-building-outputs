import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const Color _accentLight = Color(0xFF3F6B5D);
  static const Color _accentDark = Color(0xFF9AC8B7);

  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: _accentLight,
          brightness: Brightness.light,
        ).copyWith(
          primary: _accentLight,
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFFDCEAE4),
          onPrimaryContainer: const Color(0xFF173A2F),
          secondary: const Color(0xFF5B605D),
          onSecondary: Colors.white,
          secondaryContainer: const Color(0xFFE7E9E6),
          onSecondaryContainer: const Color(0xFF1B1D1C),
          surface: const Color(0xFFFAFAF8),
          onSurface: const Color(0xFF1B1D1C),
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: Colors.white,
          surfaceContainer: const Color(0xFFF1F2EF),
          surfaceContainerHigh: const Color(0xFFEBEDEA),
          surfaceContainerHighest: const Color(0xFFE5E7E4),
          onSurfaceVariant: const Color(0xFF5B605D),
          outline: const Color(0xFF8B908C),
          outlineVariant: const Color(0xFFE3E5E1),
          inverseSurface: const Color(0xFF2E3230),
          onInverseSurface: const Color(0xFFF1F2EF),
          surfaceTint: Colors.transparent,
        );
    return _build(scheme);
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: _accentDark,
          brightness: Brightness.dark,
        ).copyWith(
          primary: _accentDark,
          onPrimary: const Color(0xFF0E2F25),
          primaryContainer: const Color(0xFF24453A),
          onPrimaryContainer: const Color(0xFFCBE7DC),
          secondary: const Color(0xFFA9AEAA),
          onSecondary: const Color(0xFF1B1D1C),
          secondaryContainer: const Color(0xFF2C302D),
          onSecondaryContainer: const Color(0xFFE6E8E6),
          surface: const Color(0xFF121413),
          onSurface: const Color(0xFFE6E8E6),
          surfaceContainerLowest: const Color(0xFF0E100F),
          surfaceContainerLow: const Color(0xFF1A1D1B),
          surfaceContainer: const Color(0xFF1E211F),
          surfaceContainerHigh: const Color(0xFF262A27),
          surfaceContainerHighest: const Color(0xFF30342F),
          onSurfaceVariant: const Color(0xFFA8ADA8),
          outline: const Color(0xFF767B77),
          outlineVariant: const Color(0xFF30342F),
          inverseSurface: const Color(0xFFE6E8E6),
          onInverseSurface: const Color(0xFF1B1D1C),
          surfaceTint: Colors.transparent,
        );
    return _build(scheme);
  }

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final textTheme = base.textTheme
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface)
        .copyWith(
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontSize: 26,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
          titleSmall: base.textTheme.titleSmall?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 1.6,
          ),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.55,
          ),
          bodySmall: base.textTheme.bodySmall?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
          labelMedium: base.textTheme.labelMedium?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
          labelSmall: base.textTheme.labelSmall?.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
        );

    return base.copyWith(
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      dividerColor: scheme.outlineVariant,
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
            size: 24,
          );
        }),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: scheme.onSurfaceVariant),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      splashFactory: InkRipple.splashFactory,
    );
  }
}
