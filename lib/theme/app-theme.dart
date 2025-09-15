import 'package:flutter/material.dart';

class AppTheme {
  static final dark = ThemeData(
    fontFamily: 'Geist',
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Colors.black, // #000
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    colorScheme: const ColorScheme.dark(
      background: Colors.black,
      primary: Color(0xFFFFA500), // Orange accent
      onPrimary: Colors.white,
      secondary: Color(0xFF00D2B8), // “accent” secondario
      onBackground: Colors.white,
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 20,
        color: Colors.white,
      ),
      bodyMedium: TextStyle(fontSize: 16, color: Colors.white),
    ),
  );
}
