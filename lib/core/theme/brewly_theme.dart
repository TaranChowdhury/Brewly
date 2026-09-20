import 'package:flutter/material.dart';

abstract final class BrewlyColors {
  static const ink = Color(0xFF0D0E10);
  static const panel = Color(0xFF15171A);
  static const panelRaised = Color(0xFF1B1E21);
  static const line = Color(0xFF32363B);
  static const ivory = Color(0xFFF4EEE8);
  static const muted = Color(0xFF9DA1A6);
  static const lime = Color(0xFFC9FF4A);
  static const roast = Color(0xFFB98458);
}

abstract final class BrewlyTheme {
  static final dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: BrewlyColors.ink,
    colorScheme: const ColorScheme.dark(
      primary: BrewlyColors.lime,
      onPrimary: BrewlyColors.ink,
      surface: BrewlyColors.panel,
      onSurface: BrewlyColors.ivory,
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: BrewlyColors.ivory,
        fontSize: 32,
        fontWeight: FontWeight.w600,
        letterSpacing: -1.2,
      ),
      titleLarge: TextStyle(
        color: BrewlyColors.ivory,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: TextStyle(color: BrewlyColors.muted, fontSize: 15),
      labelMedium: TextStyle(
        color: BrewlyColors.muted,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
      ),
    ),
  );
}
