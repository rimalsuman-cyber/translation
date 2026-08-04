import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const background = Color(0xFF0B0B0B);
  static const primary = Color(0xFF6D28D9);
  static const secondary = Color(0xFFFF7A00);
  static const accentGreen = Color(0xFF22C55E);
  static const accentRed = Color(0xFFEF4444);
  static const card = Color(0xFF1A1A1A);
  static const text = Color(0xFFF8FAFC);
  static const mutedText = Color(0xFF9CA3AF);

  static const brandGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const backgroundGradient = LinearGradient(
    colors: [
      background,
      Color(0xFF111014),
      Color(0xFF160F0A),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
