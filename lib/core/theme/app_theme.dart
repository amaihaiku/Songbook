import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Color Palette (Adaptive Performance Themes)

  // Midnight Mode (Default)
  static const Color midnightBackground = Color(0xFF000000);
  static const Color midnightPrimaryText = Color(0xFFF5F5F7);
  static const Color midnightAccent = Color(0xFF0A84FF); // System Blue
  static const Color midnightSecondaryText = Color(0xFF8E8E93);

  // Paper Mode (High Contrast/Outdoor)
  static const Color paperBackground = Color(0xFFFCFAF2); // Eggshell
  static const Color paperPrimaryText = Color(0xFF1C1C1E);
  static const Color paperAccent = Color(0xFF0056B3);
  static const Color paperSecondaryText = Color(0xFF8E8E93);

  static ThemeData get midnightTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: midnightBackground,
      colorScheme: const ColorScheme.dark(
        primary: midnightAccent,
        surface: midnightBackground,
        onSurface: midnightPrimaryText,
      ),
      textTheme: _getTextTheme(midnightPrimaryText, midnightSecondaryText),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent, // For Glassmorphism
        elevation: 0,
        iconTheme: IconThemeData(color: midnightPrimaryText),
        titleTextStyle: TextStyle(color: midnightPrimaryText, fontSize: 20, fontWeight: FontWeight.w600),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: midnightAccent,
        foregroundColor: midnightPrimaryText,
      ),
      useMaterial3: true,
    );
  }

  static ThemeData get paperTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: paperBackground,
      colorScheme: const ColorScheme.light(
        primary: paperAccent,
        surface: paperBackground,
        onSurface: paperPrimaryText,
      ),
      textTheme: _getTextTheme(paperPrimaryText, paperSecondaryText),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent, // For Glassmorphism
        elevation: 0,
        iconTheme: IconThemeData(color: paperPrimaryText),
        titleTextStyle: TextStyle(color: paperPrimaryText, fontSize: 20, fontWeight: FontWeight.w600),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: paperAccent,
        foregroundColor: paperBackground,
      ),
      useMaterial3: true,
    );
  }

  static TextTheme _getTextTheme(Color primaryColor, Color secondaryColor) {
    return TextTheme(
      // Lyrics
      bodyLarge: GoogleFonts.notoSans(
        fontSize: 20,
        fontWeight: FontWeight.w400,
        color: primaryColor,
      ),
      bodyMedium: GoogleFonts.notoSans(
        fontSize: 18,
        fontWeight: FontWeight.w400,
        color: primaryColor,
      ),
      // Chords & Tabs
      labelLarge: GoogleFonts.notoSansMono(
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      // Titles
      headlineMedium: GoogleFonts.notoSans(
        fontSize: 28,
        fontWeight: FontWeight.w600, // SF-style semi-bold
        color: primaryColor,
      ),
      headlineSmall: GoogleFonts.notoSans(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: primaryColor,
      ),
      titleMedium: GoogleFonts.notoSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: secondaryColor,
      ),
    );
  }
}
