import 'package:book_borrowing_app/core/constants/app_colors.dart';
import 'package:book_borrowing_app/core/theme/lumen_tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.background,
      secondary: AppColors.secondary,
      onSecondary: AppColors.textDark,
      error: AppColors.dangerLight,
      onError: AppColors.background,
      surface: AppColors.surfaceLight,
      onSurface: AppColors.sharpInk,

      onSurfaceVariant: AppColors.textMutedLight,
      outline: AppColors.muted,
      outlineVariant: Color(0x7AB39484), // 48% Dusty Taupe border
      primaryContainer: AppColors.textDark,
      onPrimaryContainer: AppColors.secondary,
      secondaryContainer: AppColors.secondary,
      onSecondaryContainer: AppColors.textDark,
      surfaceContainerHighest: AppColors.surfaceAltLight,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBg: AppColors.background,
      cardBg: AppColors.surfaceLight,
      textColor: AppColors.sharpInk,
      mutedText: AppColors.textMutedLight,
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primaryDark,
      onPrimary: AppColors.background,
      secondary: AppColors.secondary,
      onSecondary: AppColors.textDark,
      error: AppColors.dangerDark,
      onError: AppColors.background,
      surface: AppColors.darkCard,
      onSurface: AppColors.background,

      onSurfaceVariant: AppColors.muted,
      outline: AppColors.textDark,
      outlineVariant: AppColors.textDark,
      primaryContainer: AppColors.darkDock,
      onPrimaryContainer: AppColors.secondary,
      secondaryContainer: Color(0x29FFE3B3),
      onSecondaryContainer: AppColors.secondary,
      surfaceContainerHighest: AppColors.darkSurfaceAlt,

      inverseSurface: AppColors.darkSurfaceAlt, // #353131
      onInverseSurface: AppColors.background, // #FFF4E3 (crisp cream text)
      inversePrimary:
          AppColors.secondary, // #FFE3B3 (warm apricot icon & action)
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBg: AppColors.darkBackground,
      cardBg: AppColors.darkCard,
      textColor: AppColors.background,
      mutedText: AppColors.muted,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBg,
    required Color cardBg,
    required Color textColor,
    required Color mutedText,
  }) {
    final baseText = GoogleFonts.dmSansTextTheme().apply(
      bodyColor: textColor,
      displayColor: textColor,
    );

    final textTheme = baseText.copyWith(
      headlineMedium: GoogleFonts.fraunces(
        color: textColor,
        fontWeight: FontWeight.w700,
        fontSize: 24,
      ),

      titleLarge: GoogleFonts.fraunces(
        color: textColor,
        fontWeight: FontWeight.w700,
        fontSize: 20,
      ),

      titleMedium: GoogleFonts.fraunces(
        color: textColor,
        fontWeight: FontWeight.w700,
        fontSize: 16,
      ),

      titleSmall: GoogleFonts.fraunces(
        color: textColor,
        fontWeight: FontWeight.w700,
        fontSize: 14,
      ),

      bodySmall: GoogleFonts.dmSans(color: mutedText, fontSize: 12),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      extensions: [
        colorScheme.brightness == Brightness.dark
            ? LumenTokens.dark
            : LumenTokens.light,
      ],
      scaffoldBackgroundColor: scaffoldBg,
      dividerColor: colorScheme.outlineVariant,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(18),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size.fromHeight(48),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardBg,
        hintStyle: TextStyle(color: mutedText, fontSize: 15),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardBg,
        selectedColor: colorScheme.primary,
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: const StadiumBorder(),
        showCheckmark: false,
        labelStyle: GoogleFonts.dmSans(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: GoogleFonts.dmSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: colorScheme.onInverseSurface,
        ),
        actionTextColor: colorScheme.inversePrimary,
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
    );
  }
}
