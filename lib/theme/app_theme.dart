// lib/theme/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  // Palette — dark productivity aesthetic with neon accents
  static const bg = Color(0xFF0E0F14);
  static const surface = Color(0xFF1A1B23);
  static const surfaceElevated = Color(0xFF22242F);
  static const border = Color(0xFF2E3042);
  static const textPrimary = Color(0xFFF0F0F8);
  static const textSecondary = Color(0xFF8B8FA8);
  static const accentPurple = Color(0xFF7C6FFF);
  static const accentGreen = Color(0xFF4FFFB0);
  static const accentRed = Color(0xFFFF4F6E);
  static const accentOrange = Color(0xFFFF9A3C);

  static const List<String> presetColors = [
    '#7C6FFF', // purple
    '#4FFFB0', // green
    '#FF9A3C', // orange
    '#FF4F6E', // red
    '#4FC3F7', // blue
    '#F8BBD9', // pink
    '#FFF176', // yellow
    '#A5D6A7', // soft green
  ];

  static const List<String> presetEmojis = [
    '📝', '💻', '📚', '🎨', '📱', '🏃', '🎯', '🧠',
    '📊', '🎵', '✏️', '🔬', '🌐', '📷', '⚡', '🛠️',
  ];

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          background: bg,
          surface: surface,
          primary: accentPurple,
          secondary: accentGreen,
          error: accentRed,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
          iconTheme: IconThemeData(color: textPrimary),
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
              color: textPrimary, fontSize: 48, fontWeight: FontWeight.w800),
          headlineMedium: TextStyle(
              color: textPrimary, fontSize: 28, fontWeight: FontWeight.w700),
          titleLarge: TextStyle(
              color: textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(color: textPrimary, fontSize: 16),
          bodyMedium: TextStyle(color: textSecondary, fontSize: 14),
          labelSmall: TextStyle(
              color: textSecondary,
              fontSize: 11,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w500),
        ),
        dividerColor: border,
      );
}