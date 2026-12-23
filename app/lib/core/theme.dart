import 'package:flutter/material.dart';

/// "Calm protection" tokens (spec 8.1).
abstract final class Tokens {
  static const deepTeal = Color(0xFF0B3F46);
  static const teal = Color(0xFF147D78);
  static const mint = Color(0xFFDDF3EA);
  static const amber = Color(0xFFF2B544);
  static const red = Color(0xFFC94747);
  static const background = Color(0xFFF6F8F7);
  static const surface = Color(0xFFFFFFFF);
  static const text = Color(0xFF183238);
  static const secondaryText = Color(0xFF607277);
}

ThemeData safeLinkTheme() {
  const minSize = Size.fromHeight(52);
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Tokens.deepTeal,
      primary: Tokens.deepTeal,
      secondary: Tokens.teal,
      surface: Tokens.surface,
      onSurface: Tokens.text,
      onSurfaceVariant: Tokens.secondaryText,
      error: Tokens.red,
    ),
    scaffoldBackgroundColor: Tokens.background,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: minSize),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: minSize),
    ),
    cardTheme: const CardThemeData(color: Tokens.surface, elevation: 0.5),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}
