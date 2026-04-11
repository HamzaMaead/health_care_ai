import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Medical-Modern Colors
  static const Color azureBlue = Color(0xFF1E88E5); // Primary, Trust
  static const Color emeraldGreen = Color(0xFF43A047); // Success, Health
  static const Color softCrimson = Color(0xFFE53935); // Alert, Emergency
  static const Color pureWhite = Color(0xFFFFFFFF); // Background
  static const Color lightBackground = Color(0xFFF5F7FA); // App Background
  static const Color textColor = Color(0xFF2C3E50); // General text
  static const Color subtitleColor = Color(0xFF7F8C8D); // Subtitles

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: azureBlue,
      scaffoldBackgroundColor: lightBackground,
      colorScheme: ColorScheme.light(
        primary: azureBlue,
        secondary: emeraldGreen,
        error: softCrimson,
        surface: pureWhite,
        onSurface: textColor,
        onSurfaceVariant: subtitleColor,
      ),
      cardTheme: CardThemeData(
        color: pureWhite,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      textTheme: GoogleFonts.cairoTextTheme().copyWith(
        displayLarge: GoogleFonts.cairo(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
        bodyLarge: GoogleFonts.cairo(color: textColor, fontSize: 16),
        bodyMedium: GoogleFonts.cairo(color: subtitleColor, fontSize: 14),
        bodySmall: GoogleFonts.cairo(color: subtitleColor, fontSize: 12),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: lightBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: textColor),
        titleTextStyle: GoogleFonts.cairo(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: azureBlue,
          foregroundColor: pureWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: azureBlue,
      scaffoldBackgroundColor: const Color(0xFF121212),
      colorScheme: ColorScheme.dark(
        primary: azureBlue,
        secondary: emeraldGreen,
        error: softCrimson,
        surface: const Color(0xFF1E1E1E),
        onSurface: Colors.white,
        onSurfaceVariant: Colors.white70,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF1E1E1E),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      ),
      textTheme: GoogleFonts.cairoTextTheme().copyWith(
        displayLarge: GoogleFonts.cairo(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
        bodyLarge: GoogleFonts.cairo(color: Colors.white, fontSize: 16),
        bodyMedium: GoogleFonts.cairo(color: Colors.white70, fontSize: 14),
        bodySmall: GoogleFonts.cairo(color: Colors.white60, fontSize: 12),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: GoogleFonts.cairo(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: azureBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
