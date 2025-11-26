import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF00D9FF);
  static const Color accent = Color(0xFFE01E5A);

  static const Color gradientStart = Color(0xFF7F5AF0);
  static const Color gradientEnd = Color(0xFF00D9FF);

  static const Color bgDark = Color(0xFF0a1628);
  static const Color bgLight = Color(0xFF1a2332);

  static const Color cardBg = Color(0x991e293b);

  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textGray = Color(0xFF94a3b8);
  static const Color textDarkGray = Color(0xFF64748b);

  static const Color border = Color(0x1AFFFFFF);

  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  static LinearGradient get bgGradient => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [bgDark, bgLight],
      );

  static LinearGradient get primaryGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [gradientStart, gradientEnd],
      );
}
