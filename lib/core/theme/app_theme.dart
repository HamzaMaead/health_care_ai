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
      ),
      textTheme: GoogleFonts.cairoTextTheme().copyWith(
        displayLarge: GoogleFonts.cairo(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
        bodyLarge: GoogleFonts.cairo(color: textColor, fontSize: 16),
        bodyMedium: GoogleFonts.cairo(color: subtitleColor, fontSize: 14),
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
      // cardTheme: CardTheme(
      //   color: pureWhite,
      //   elevation: 2,
      //   shadowColor: Colors.black.withValues(alpha: 0.05),
      //   shape: RoundedRectangleBorder(
      //     borderRadius: BorderRadius.circular(16),
      //   ),
      // ),
    );
  }
}
