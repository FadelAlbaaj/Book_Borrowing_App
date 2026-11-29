import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class AppTheme {
  //we will change them i think
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,

      primary: AppColors.primary,
      onPrimary: AppColors.background,

      secondary: AppColors.secondary,
      onSecondary: AppColors.textDark,

      error: AppColors.primary,
      onError: AppColors.background,

      surface: AppColors.background,
      onSurface: AppColors.textDark,

      outline: AppColors.muted,
      outlineVariant: AppColors.muted,

      primaryContainer: AppColors.secondary,
      onPrimaryContainer: AppColors.textDark,

      secondaryContainer: AppColors.secondary,
      onSecondaryContainer: AppColors.textDark,

      surfaceContainerHighest: AppColors.secondary,
      onSurfaceVariant: AppColors.textDark,
    );
    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBg: AppColors.background,
      cardBg: AppColors.secondary,
      textColor: AppColors.textDark,
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,

      primary: AppColors.primaryDark,
      onPrimary: AppColors.background,

      secondary: AppColors.secondary,
      onSecondary: AppColors.textDark,

      error: AppColors.secondary,
      onError: AppColors.textDark,

      surface: AppColors.darkBackground,
      onSurface: AppColors.background,

      primaryContainer: AppColors.primary,
      onPrimaryContainer: AppColors.background,

      outline: AppColors.muted,
      outlineVariant: AppColors.muted,

      secondaryContainer: AppColors.secondary,
      onSecondaryContainer: AppColors.textDark,

      surfaceContainerHighest: AppColors.primary,
      onSurfaceVariant: AppColors.secondary,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBg: AppColors.darkBackground,
      cardBg: AppColors.darkCard,
      textColor: AppColors.background,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBg,
    required Color cardBg,
    required Color textColor,
  }) {
    final isDark = colorScheme.brightness == Brightness.dark;
    //here we can add theme for every element for the entire app
    //(soon for the date picker, cards, text, navigation bar, buttons, inputs, chip theme etc..)
    // i am going to put the AppBar theme initially (we will change it later)
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      dividerColor: AppColors.muted,

      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),

      textTheme: TextTheme(
        headlineMedium: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: TextStyle(color: textColor, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(color: textColor, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: textColor),
        bodyMedium: TextStyle(color: textColor),
        labelLarge: const TextStyle(
          color: AppColors.background,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

//#AA1415 (170,20,21) for dark theme (alternative to burgundy) and a softer dark color for the background
