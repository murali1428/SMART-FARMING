import 'package:farmer_signal/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'light_theme.dart';
import 'dark_theme.dart';

class AppTheme {
  static ThemeData get light => lightTheme;
  static ThemeData get dark => darkTheme;
}

extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  bool get isDark => theme.brightness == Brightness.dark;
  Color get cardBg => theme.cardColor;
  Color get textDarkNavy => isDark ? Colors.white : const Color(0xFF0B2545);
  Color get textMutedGrey => isDark ? Colors.white60 : const Color(0xFF758696);
  Color get inputFill => isDark ? const Color(0xFF2C2C2C) : Colors.white;
  Color get inputBorderColor =>
      isDark ? Colors.white24 : const Color(0xFFCFD8DC);
  Color get scaffoldBg => theme.scaffoldBackgroundColor;
  Color get dividerColor => theme.dividerColor;

  TextStyle get titleStyle => TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.bold,
    color: isDark ? colorScheme.primary : AppConstants.primaryGreen,
    letterSpacing: 0.8,
  );

  TextStyle get subtitleStyle => const TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppConstants.accentCyan,
    letterSpacing: 0.3,
  );

  TextStyle get cardTitleStyle => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: textDarkNavy,
    letterSpacing: 0.5,
  );

  TextStyle get labelStyle => TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.bold,
    color: textMutedGrey,
    letterSpacing: 1.0,
  );

  TextStyle get inputTextStyle => TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.normal,
    color: textDarkNavy,
  );

  TextStyle get buttonTextStyle => const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 0.5,
  );

  TextStyle get footerStyle => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: textMutedGrey,
  );
}
