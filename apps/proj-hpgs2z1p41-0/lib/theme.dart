import 'package:flutter/material.dart';

import 'models.dart';

const Color _seedColor = Color(0xFF0E7568);

const List<Color> memberAvatarPalette = <Color>[
  Color(0xFF0F766E),
  Color(0xFFB4532A),
  Color(0xFF4457A5),
  Color(0xFF9B3F72),
  Color(0xFF5C6B1F),
  Color(0xFF6D4AA6),
  Color(0xFF0E6F8A),
  Color(0xFFA34A2E),
];

Color memberAvatarColor(int index) =>
    memberAvatarPalette[index % memberAvatarPalette.length];

Color categoryTone(ExpenseCategory category, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return switch (category) {
    ExpenseCategory.food =>
      dark ? const Color(0xFFFFB86B) : const Color(0xFFB45309),
    ExpenseCategory.housing =>
      dark ? const Color(0xFFA8BEFF) : const Color(0xFF3F5DA8),
    ExpenseCategory.transport =>
      dark ? const Color(0xFF6ED6EC) : const Color(0xFF0E7490),
    ExpenseCategory.entertainment =>
      dark ? const Color(0xFFFF9CC8) : const Color(0xFFBE185D),
    ExpenseCategory.groceries =>
      dark ? const Color(0xFF7FE0A0) : const Color(0xFF15803D),
    ExpenseCategory.coffee =>
      dark ? const Color(0xFFDDB180) : const Color(0xFF8A5A2B),
    ExpenseCategory.other =>
      dark ? const Color(0xFFC1C8D4) : const Color(0xFF5B6472),
  };
}

class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  static const AppSemanticColors light = AppSemanticColors(
    success: Color(0xFF1B7A43),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFD6F2E1),
    onSuccessContainer: Color(0xFF063B1D),
    warning: Color(0xFF8A5A00),
    warningContainer: Color(0xFFFFE2A8),
    onWarningContainer: Color(0xFF2D1B00),
  );

  static const AppSemanticColors dark = AppSemanticColors(
    success: Color(0xFF7CDCA5),
    onSuccess: Color(0xFF00391C),
    successContainer: Color(0xFF14512F),
    onSuccessContainer: Color(0xFFC8F7D9),
    warning: Color(0xFFF4BE5E),
    warningContainer: Color(0xFF5D3F00),
    onWarningContainer: Color(0xFFFFE2A8),
  );

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) {
      return this;
    }
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
    );
  }
}

AppSemanticColors semanticColorsOf(BuildContext context) {
  final theme = Theme.of(context);
  return theme.extension<AppSemanticColors>() ??
      (theme.brightness == Brightness.dark
          ? AppSemanticColors.dark
          : AppSemanticColors.light);
}

ThemeData buildAppTheme(Brightness brightness) {
  final bool isDark = brightness == Brightness.dark;
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: _seedColor,
    brightness: brightness,
  );
  final AppSemanticColors semantic =
      isDark ? AppSemanticColors.dark : AppSemanticColors.light;

  final ThemeData base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
  );

  final TextTheme text = base.textTheme.copyWith(
    displaySmall: base.textTheme.displaySmall?.copyWith(
      fontWeight: FontWeight.w900,
      letterSpacing: -0.6,
      height: 1.12,
    ),
    headlineMedium: base.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w900,
      letterSpacing: -0.4,
      height: 1.18,
    ),
    headlineSmall: base.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
      height: 1.22,
    ),
    titleLarge: base.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w800,
      height: 1.28,
    ),
    titleMedium: base.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w800,
      height: 1.3,
    ),
    titleSmall: base.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w700,
      height: 1.32,
    ),
    bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.45),
    bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.45),
    bodySmall: base.textTheme.bodySmall?.copyWith(height: 1.4),
    labelLarge:
        base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
    labelMedium:
        base.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
    labelSmall:
        base.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
  );

  final InputBorder inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide.none,
  );

  OutlineInputBorder outline(Color color, [double width = 1.5]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    extensions: <ThemeExtension<dynamic>>[semantic],
    scaffoldBackgroundColor: scheme.surface,
    textTheme: text,
    appBarTheme: AppBarThemeData(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.headlineMedium?.copyWith(color: scheme.onSurface),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: scheme.primaryContainer,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
        final bool selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11.5,
          height: 1.2,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
        final bool selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 26,
          color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        );
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 56),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: BorderSide(color: scheme.outlineVariant),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor:
          scheme.surfaceContainerHighest.withValues(alpha: isDark ? 0.55 : 0.7),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: inputBorder,
      enabledBorder: outline(scheme.outlineVariant.withValues(alpha: 0.7), 1),
      focusedBorder: outline(scheme.primary, 2),
      errorBorder: outline(scheme.error, 1.5),
      focusedErrorBorder: outline(scheme.error, 2),
      disabledBorder: outline(scheme.outlineVariant.withValues(alpha: 0.4), 1),
      labelStyle: TextStyle(
          color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
      floatingLabelStyle:
          TextStyle(color: scheme.primary, fontWeight: FontWeight.w700),
      hintStyle:
          TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.8)),
      errorStyle: TextStyle(
          color: scheme.error, fontWeight: FontWeight.w600, height: 1.35),
      errorMaxLines: 3,
      prefixIconColor: scheme.onSurfaceVariant,
      suffixIconColor: scheme.onSurfaceVariant,
      suffixStyle: TextStyle(
          color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      selectedColor: scheme.secondaryContainer,
      disabledColor: scheme.surfaceContainerHighest,
      checkmarkColor: scheme.onSecondaryContainer,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      pressElevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      labelStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      secondaryLabelStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: scheme.onSecondaryContainer,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      showCheckmark: true,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      modalBackgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: false,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      contentTextStyle:
          text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: TextStyle(
        color: scheme.onInverseSurface,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      actionTextColor: scheme.inversePrimary,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.5),
      thickness: 1,
      space: 1,
    ),
  );
}

String formatMoney(int cents, {bool withCurrency = true}) {
  final String sign = cents < 0 ? '-' : '';
  final int absolute = cents.abs();
  final String whole = (absolute ~/ 100).toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (Match match) => '${match[1]},',
      );
  final String fraction = (absolute % 100).toString().padLeft(2, '0');
  return '$sign$whole.$fraction${withCurrency ? ' ر.س' : ''}';
}

String formatAmountInput(int cents) {
  if (cents % 100 == 0) {
    return (cents ~/ 100).toString();
  }
  return (cents / 100).toStringAsFixed(2);
}

int? parseAmountToCents(String raw) {
  final StringBuffer buffer = StringBuffer();
  for (final int rune in raw.trim().runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(rune - 0x0660 + 0x30);
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(rune - 0x06F0 + 0x30);
    } else if (rune == 0x066B) {
      buffer.write('.');
    } else if ((rune >= 0x30 && rune <= 0x39) || rune == 0x2E || rune == 0x2C) {
      buffer.writeCharCode(rune);
    }
  }
  String normalized = buffer.toString();
  if (normalized.isEmpty) {
    return null;
  }
  if (normalized.contains(',')) {
    if (!normalized.contains('.') &&
        RegExp(r'^\d+,\d{1,2}$').hasMatch(normalized)) {
      normalized = normalized.replaceAll(',', '.');
    } else {
      normalized = normalized.replaceAll(',', '');
    }
  }
  if ('.'.allMatches(normalized).length > 1) {
    return null;
  }
  final double? value = double.tryParse(normalized);
  if (value == null || !value.isFinite || value <= 0) {
    return null;
  }
  final int cents = (value * 100).round();
  if (cents <= 0 || cents > 999999999) {
    return null;
  }
  return cents;
}

String formatRelativeDate(DateTime date, {DateTime? now}) {
  final DateTime current = now ?? DateTime.now();
  final DateTime today = DateTime(current.year, current.month, current.day);
  final DateTime day = DateTime(date.year, date.month, date.day);
  final int difference = today.difference(day).inDays;
  if (difference <= 0) {
    return 'اليوم';
  }
  if (difference == 1) {
    return 'أمس';
  }
  if (difference == 2) {
    return 'منذ يومين';
  }
  if (difference <= 10) {
    return 'منذ $difference أيام';
  }
  if (difference < 30) {
    return 'منذ $difference يوماً';
  }
  return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
}

String expenseCountLabel(int count) {
  if (count == 1) {
    return 'مصروف واحد';
  }
  if (count == 2) {
    return 'مصروفان';
  }
  if (count >= 3 && count <= 10) {
    return '$count مصروفات';
  }
  return '$count مصروفاً';
}

String memberCountLabel(int count) {
  if (count == 1) {
    return 'عضو واحد';
  }
  if (count == 2) {
    return 'عضوان';
  }
  if (count >= 3 && count <= 10) {
    return '$count أعضاء';
  }
  return '$count عضواً';
}

String receiptCountLabel(int count) {
  if (count == 0) {
    return 'بلا إشعارات';
  }
  if (count == 1) {
    return 'إشعار واحد';
  }
  if (count == 2) {
    return 'إشعاران';
  }
  if (count >= 3 && count <= 10) {
    return '$count إشعارات';
  }
  return '$count إشعاراً';
}

String transferCountLabel(int count) {
  if (count == 0) {
    return 'لا تحويلات';
  }
  if (count == 1) {
    return 'تحويل واحد';
  }
  if (count == 2) {
    return 'تحويلان';
  }
  if (count >= 3 && count <= 10) {
    return '$count تحويلات';
  }
  return '$count تحويلاً';
}

String debtorCountLabel(int count) {
  if (count == 0) {
    return 'لا مدينين';
  }
  if (count == 1) {
    return 'مدين واحد';
  }
  if (count == 2) {
    return 'مدينان';
  }
  if (count >= 3 && count <= 10) {
    return '$count مدينون';
  }
  return '$count مديناً';
}

String creditorCountLabel(int count) {
  if (count == 0) {
    return 'لا دائنين';
  }
  if (count == 1) {
    return 'دائن واحد';
  }
  if (count == 2) {
    return 'دائنان';
  }
  if (count >= 3 && count <= 10) {
    return '$count دائنون';
  }
  return '$count دائناً';
}
