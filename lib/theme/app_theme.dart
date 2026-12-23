import 'package:flutter/material.dart';

class AppTheme {
  static Color cardColor(BuildContext context) =>
      Theme.of(context).colorScheme.surface;

  static Color borderColor(BuildContext context) =>
      Theme.of(context).colorScheme.outlineVariant;

  static const Color primaryBlue = Color(0xFF0284C7);
  static const Color darkBlue = Color(0xFF0369A1);
  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color darkBg = Color(0xFF0F172A);
  static const Color darkCard = Color(0xFF1E293B);

  static ThemeData get lightTheme {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: primaryBlue,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE0F2FE),
      onPrimaryContainer: Color(0xFF0C4A6E),
      secondary: darkBlue,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFBAE6FD),
      onSecondaryContainer: Color(0xFF082F49),
      error: Color(0xFFDC2626),
      onError: Colors.white,
      errorContainer: Color(0xFFFEE2E2),
      onErrorContainer: Color(0xFF7F1D1D),
      surface: Colors.white,
      onSurface: Color(0xFF0F172A),
      surfaceContainerLowest: lightBg,
      onSurfaceVariant: Color(0xFF475569),
      outlineVariant: Color(0xFFE2E8F0),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: lightBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );
  }

  static ThemeData get darkTheme {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF38BDF8),
      onPrimary: Color(0xFF082F49),
      primaryContainer: Color(0xFF0369A1),
      onPrimaryContainer: Colors.white,
      secondary: Color(0xFF7DD3FC),
      onSecondary: Color(0xFF0C4A6E),
      secondaryContainer: Color(0xFF0C4A6E),
      onSecondaryContainer: Colors.white,
      error: Color(0xFFF87171),
      onError: Color(0xFF450A0A),
      errorContainer: Color(0xFF7F1D1D),
      onErrorContainer: Color(0xFFFEE2E2),
      surface: darkCard,
      onSurface: Color(0xFFF1F5F9),
      surfaceContainerLowest: darkBg,
      onSurfaceVariant: Color(0xFF94A3B8),
      outlineVariant: Color(0xFF334155),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkCard,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );
  }
}