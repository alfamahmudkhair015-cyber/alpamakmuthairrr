import 'package:flutter/material.dart';

class AdminAppTheme {
  // Primary colors
  static const Color primary = Color(0xFF00677D);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF00B4D8);
  static const Color onPrimaryContainer = Color(0xFF00414F);

  // Secondary colors
  static const Color secondary = Color(0xFF006780);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFF5ED8FF);
  static const Color onSecondaryContainer = Color(0xFF005C72);

  // Tertiary colors
  static const Color tertiary = Color(0xFF005AC2);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF76A4FF);

  // Surface colors
  static const Color surface = Color(0xFFF5FAFD);
  static const Color onSurface = Color(0xFF171C1F);
  static const Color surfaceVariant = Color(0xFFDEE3E6);
  static const Color onSurfaceVariant = Color(0xFF3D494D);
  static const Color outline = Color(0xFF6D797C);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFEFF4F7);
  static const Color surfaceContainer = Color(0xFFE9EFF1);
  static const Color surfaceContainerHigh = Color(0xFFE3E9EC);
  static const Color surfaceContainerHighest = Color(0xFFDEE3E6);

  // Status colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // Background
  static const Color background = Color(0xFFF5FAFD);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      colorScheme: const ColorScheme.light(
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondary,
        onSecondary: onSecondary,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSecondaryContainer,
        tertiary: tertiary,
        onTertiary: onTertiary,
        surface: surface,
        onSurface: onSurface,
        error: error,
        onError: onError,
        errorContainer: errorContainer,
        onErrorContainer: onErrorContainer,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }
}
