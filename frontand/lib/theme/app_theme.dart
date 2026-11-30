import 'package:flutter/material.dart';

class AppTheme {
  // Palet Warna Figma BakpaoKu
  static const Color creamBg = Color(0xFFFFF9F2);
  static const Color creamCard = Color(0xFFFFF4E6);
  static const Color primaryOrange = Color(0xFFE76F51);
  static const Color secondaryOrange = Color(0xFFF4A261);
  static const Color brown = Color(0xFF8B4513);
  static const Color darkBrown = Color(0xFF3E2723);
  static const Color textMuted = Color(0xFF8D7B68);
  static const Color textDark = Color(0xFF2B2118);
  static const Color successGreen = Color(0xFF2A9D8F);
  static const Color dangerRed = Color(0xFFE63946);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: creamBg,
      primaryColor: primaryOrange,
      colorScheme: const ColorScheme.light(
        primary: primaryOrange,
        secondary: secondaryOrange,
        surface: Colors.white,
        error: dangerRed,
      ),
      fontFamily: 'Poppins',
      appBarTheme: const AppBarTheme(
        backgroundColor: creamBg,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: darkBrown),
        titleTextStyle: TextStyle(
          color: darkBrown,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryOrange,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEAD8C0), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEAD8C0), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryOrange, width: 1.5),
        ),
        hintStyle: const TextStyle(color: Color(0xFFAFA295), fontSize: 13),
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: Color(0xFFF1E3D3), width: 1),
        ),
      ),
    );
  }
}
