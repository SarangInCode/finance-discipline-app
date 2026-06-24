import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color bg = Color(0xFF000000);
  static const Color surface = Color(0xFF0A0A0A);
  static const Color glass = Color(0x0DFFFFFF);
  static const Color border = Color(0x1AFFFFFF);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color waste = Color(0xFFF87171);
  static const Color necessary = Color(0xFF4ADE80);
  static const Color vaultGold = Color(0xFFFBBF24);
  static const Color purple = Color(0xFFA855F7);
  static const Color pink = Color(0xFFEC4899);
  static const Color indigo = Color(0xFF6366F1);
  static const Color gpayBlue = Color(0xFF60A5FA);
  static const Color ppePurple = Color(0xFFA78BFA);

  static const LinearGradient purplePink = LinearGradient(
    colors: [purple, pink],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient indigoPurple = LinearGradient(
    colors: [indigo, purple],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static ThemeData theme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bg,
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
    colorScheme: const ColorScheme.dark(
      primary: purple,
      secondary: pink,
      surface: surface,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xD9000000),
      selectedItemColor: Colors.white,
      unselectedItemColor: Color(0xFF6B7280),
    ),
  );
}

class AppColors {
  static Color glassColor(Color base, double opacity) => base.withOpacity(opacity);
}
