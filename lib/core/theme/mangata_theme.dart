import 'package:flutter/material.dart';

class MangataTheme {
  static const wine = Color(0xFF281615);
  static const wineLight = Color(0xFF7A2B1A);
  static const cream = Color(0xFFFFF3E8);
  static const creamSurface = Color(0xFFF8ECE2);
  static const red = Color(0xFFC52B1F);
  static const orange = Color(0xFFE25A25);
  static const gold = Color(0xFFE2B92F);
  static const background = Color(0xFF1A1312);

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: orange,
      brightness: Brightness.dark,
      primary: orange,
      secondary: gold,
      surface: wine,
      error: const Color(0xFFFF7675),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: wine,
      foregroundColor: cream,
      centerTitle: false,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: wine,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: creamSurface,
      labelStyle: const TextStyle(color: Color(0xFF674A40)),
      hintStyle: const TextStyle(color: Color(0xFF9B8F8B)),
      prefixIconColor: wineLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEFC4B2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEFC4B2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: orange, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: red,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
  );
}
