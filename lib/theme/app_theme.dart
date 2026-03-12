import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color pureBlack = Color(0xFF000000);
  static const Color electricCrimson = Color(0xFFFF0033);
  static const Color graphiteGrey = Color(0xFF121212);
  static const Color glassBorder = Color(0x88FF0033);

  static ThemeData get darkTheme {
    final baseTheme = ThemeData.dark(useMaterial3: true);
    return baseTheme.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: electricCrimson,
        brightness: Brightness.dark,
        primary: electricCrimson,
        onPrimary: Colors.white,
        secondary: electricCrimson,
        surface: graphiteGrey,
        background: pureBlack,
      ),
      scaffoldBackgroundColor: pureBlack,
      textTheme: GoogleFonts.spaceGroteskTextTheme(baseTheme.textTheme).copyWith(
        displayLarge: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, color: Colors.white),
        headlineMedium: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, color: Colors.white),
        titleLarge: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: graphiteGrey,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: glassBorder, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: pureBlack,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 1.2,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: electricCrimson,
          foregroundColor: Colors.white,
          textStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: electricCrimson,
        foregroundColor: Colors.white,
      ),
    );
  }

  // We'll primarily use the dark theme for "Crimson Pulse"
  static ThemeData get lightTheme => darkTheme;
}
