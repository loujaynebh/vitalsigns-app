import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF2563EB);
  static const Color background = Color(0xFF0B1120);
  static const Color surface = Color(0xFF141C2F);
  static const Color ecgLine = Color(0xFF22D3EE);

  static const Color normal = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);

  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(primary: primary, surface: surface),
      cardColor: surface,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        bodyMedium: TextStyle(color: Colors.white70),
      ),
      useMaterial3: true,
    );
  }

  static Color colorForStatus(String status) {
    switch (status) {
      case 'Normal':
        return normal;
      case 'Bradycardie':
      case 'Tachycardie':
        return warning;
      case 'Arythmie détectée':
        return danger;
      default:
        return normal;
    }
  }
}
