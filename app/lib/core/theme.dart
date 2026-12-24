import 'package:material_ui/material_ui.dart';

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

ThemeData safeLinkTheme({bool highContrast = false}) {
  const minSize = Size.fromHeight(52);
  // Keeps wrapped labels, such as Sinhala at large sizes, off the edges.
  const padding = EdgeInsets.symmetric(horizontal: 24, vertical: 12);
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Tokens.deepTeal,
      primary: Tokens.deepTeal,
      secondary: Tokens.teal,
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
