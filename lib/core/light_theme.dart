import 'package:flutter/material.dart';
import 'app_colors.dart';

final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  primaryColor: AppConstants.primaryGreen,
  primaryColorDark: AppConstants.primaryGreenDark,
  primaryColorLight: AppConstants.primaryGreenLight,
  scaffoldBackgroundColor: const Color(0xFFF9FBF9),
  cardColor: Colors.white,
  dividerColor: Colors.grey.shade200,
  dialogTheme: const DialogThemeData(
    backgroundColor: Colors.white,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppConstants.primaryGreenDark,
    foregroundColor: Colors.white,
    elevation: 0,
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.bold,
      letterSpacing: 1.0,
    ),
  ),
  colorScheme: const ColorScheme.light(
    primary: AppConstants.primaryGreenDark,
    primaryContainer: AppConstants.primaryGreen,
    secondary: AppConstants.primaryGreenLight,
    surface: Colors.white,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: AppConstants.textDarkNavy,
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: AppConstants.textDarkNavy),
    bodyMedium: TextStyle(color: AppConstants.textDarkNavy),
    titleLarge: TextStyle(color: AppConstants.textDarkNavy, fontWeight: FontWeight.bold),
  ),
);
