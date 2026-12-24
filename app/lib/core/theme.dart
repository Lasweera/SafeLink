import 'package:material_ui/material_ui.dart';

/// "Calm protection" tokens (spec 8.1), in plum rather than the specified teal.
abstract final class Tokens {
  static const deepPlum = Color(0xFF4A2158);
  static const plum = Color(0xFF7E3F8F);
  static const lilac = Color(0xFFF1E4F4);
  static const amber = Color(0xFFF2B544);
  static const red = Color(0xFFC94747);
  static const background = Color(0xFFF9F6F9);
  static const surface = Color(0xFFFFFFFF);
  static const text = Color(0xFF2B1F30);
  static const secondaryText = Color(0xFF6E6172);
}

ThemeData safeLinkTheme({bool highContrast = false}) {
  const minSize = Size.fromHeight(52);
  // Keeps wrapped labels, such as Sinhala at large sizes, off the edges.
  const padding = EdgeInsets.symmetric(horizontal: 24, vertical: 12);
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Tokens.deepPlum,
      primary: Tokens.deepPlum,
      secondary: Tokens.plum,
      surface: Tokens.surface,
      onSurface: highContrast ? Colors.black : Tokens.text,
      onSurfaceVariant: highContrast ? Colors.black : Tokens.secondaryText,
      error: highContrast ? const Color(0xFF8C1D1D) : Tokens.red,
      outline: highContrast ? Colors.black : null,
      contrastLevel: highContrast ? 1 : 0,
    ),
    scaffoldBackgroundColor: highContrast ? Tokens.surface : Tokens.background,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: minSize, padding: padding),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: minSize, padding: padding),
    ),
    cardTheme: const CardThemeData(color: Tokens.surface, elevation: 0.5),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}
