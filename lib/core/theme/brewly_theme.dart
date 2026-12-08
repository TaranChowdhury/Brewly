import 'package:flutter/material.dart';

abstract final class BrewlyColors {
  static const ink = Color(0xFF0B0B0C);
  static const panel = Color(0xFF161618);
  static const panelRaised = Color(0xFF1E1E20);
  static const line = Color(0xFF26262A);
  static const track = Color(0xFF2A2A2E);
  static const ivory = Color(0xFFF5F5F4);
  static const muted = Color(0xFF8E8E93);
  static const accentPrimary = Color(0xFF38A9FF);
  static const accentPrimaryPressed = Color(0xFF1E8FE8);
  static const accentSecondary = Color(0xFFA78BFA);
  static const accentSecondaryPressed = Color(0xFF8E6FF0);
  static const accentSubtle = Color(0x2438A9FF);
  static const accentGradient = LinearGradient(colors: [accentPrimary, accentSecondary]);
  static const roast = Color(0xFFB7B7B4);
}

abstract final class BrewlyTheme {
  static final dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: BrewlyColors.ink,
    colorScheme: const ColorScheme.dark(
      primary: BrewlyColors.accentPrimary,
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
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
      ),
    ),
  );
}
