import 'package:flutter/material.dart';

const Color kSeedColor = Color(0xFF5B5BD6);

extension SemanticColors on ColorScheme {
  Color get success => brightness == Brightness.light
      ? const Color(0xFF1E7B34)
      : const Color(0xFF8FD99B);

  Color get onSuccess => brightness == Brightness.light
      ? Colors.white
      : const Color(0xFF003912);

  Color get successContainer => brightness == Brightness.light
      ? const Color(0xFFC8F0CD)
      : const Color(0xFF1B4D24);

  Color get onSuccessContainer => brightness == Brightness.light
      ? const Color(0xFF00210A)
      : const Color(0xFFC8F0CD);
}

ThemeData buildAppTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: kSeedColor,
    brightness: brightness,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
  );
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    ),
  );
}
