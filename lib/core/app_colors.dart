import 'package:flutter/material.dart';

class AppConstants {
  // Brand & Palette Colors
  static const Color primaryGreen = Colors.green;
  static const Color primaryGreenDark = Color(0xFF1B5E20);
  static const Color primaryGreenLight = Color(0xFF4CAF50);

  // Background Gradient Colors
  static const Color bgDarkBlue = Color(0xFF0C2B47);
  static const Color bgForestGreen = Color(0xFF0B3A1A);

  // Neutral Colors

  static const Color cardBg = Colors.white;
  static const Color textDarkNavy = Color(0xFF0B2545);
  static const Color textMutedGrey = Colors.black;
  static const Color textLight = Colors.white;

  // Accent Colors
  static const Color accentCyan = Color(0xFF4DD0E1);
  static const Color inputBorder = Color(0xFFCFD8DC);
  static const Color inputFocusedBorder = Color(0xFF2E7D32);

  // Dashboard Status Colors
  static const Color statusMapped = Color(0xFF00897B);
  static const Color statusNotMapped = Color(0xFFD84315);

  // Crop Health Colors
  static const Color healthGoodBg = Color(0xFFE8F5E9);
  static const Color healthOptimalBg = Color(0xFFE3F2FD);
  static const Color healthOptimalText = Colors.blue;
  static const Color healthAttentionBg = Color(0xFFFBE9E7);
  static const Color healthAttentionText = Color(0xFFD84315);

  // Watchlist Colors
  static const Color watchBg = Colors.white;
  static const Color watchBorder = Colors.red;
  static const Color watchBadgeBg = Color(0xFFFFF8E1);
  static const Color watchBadgeText = Color(0xFFF57F17);

  // Spacing / Corner Radius
  static const double cardRadius = 32.0;
  static const double fieldRadius = 12.0;
  static const double buttonRadius = 16.0;

  // Text Styles
  static const TextStyle titleStyle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.bold,
    color: primaryGreen,
    letterSpacing: 0.8,
  );

  static const TextStyle subtitleStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: accentCyan,
    letterSpacing: 0.3,
  );

  static const TextStyle cardTitleStyle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: textDarkNavy,
    letterSpacing: 0.5,
  );

  static const TextStyle labelStyle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.bold,
    color: textMutedGrey,
    letterSpacing: 1.0,
  );

  static const TextStyle inputTextStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.normal,
    color: textDarkNavy,
  );

  static const TextStyle buttonTextStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 0.5,
  );

  static const TextStyle footerStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: textMutedGrey,
  );
}
