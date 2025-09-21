import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VibanaColors {
  static const Color primary = Color(0xFF6A1B9A);
  static const Color primaryDark = Color(0xFF4A148C);
  static const Color primaryLight = Color(0xFFE1BEE7);

  static const Color secondary = Color(0xFFFFC107);
  static const Color accent = Color(0xFF00BCD4);
  static const Color surfaceLight = Colors.white;
  static const Color onSurfaceLight = Color(0xFF212121);
  static const Color textLight = Color(0xFF333333);
  static const Color scaffoldBackgroundLight = Color(0xFFF5F5F5);

  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color onSurfaceDark = Color(0xFFE0E0E0);
  static const Color textDark = Color(0xFFF5F5F5);
  static const Color scaffoldBackgroundDark = Color(0xFF121212);

  static const Color error = Color(0xFFB00020);
  static const Color success = Color(0xFF4CAF50);
}

class VibanaTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: VibanaColors.primary,
      primaryColorDark: VibanaColors.primaryDark,
      primaryColorLight: VibanaColors.primaryLight,
      scaffoldBackgroundColor: VibanaColors.scaffoldBackgroundLight,
      colorScheme: const ColorScheme.light(
        primary: VibanaColors.primary,
        secondary: VibanaColors.secondary,
        surface: VibanaColors.surfaceLight,
        error: VibanaColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.black,
        onSurface: VibanaColors.onSurfaceLight,
        onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: VibanaColors.surfaceLight,
        iconTheme: const IconThemeData(color: VibanaColors.primary),
        titleTextStyle: GoogleFonts.poppins(
          color: VibanaColors.primary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      textTheme: _lightTextTheme,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color?>(
                (Set<WidgetState> states) {
              if (states.contains(WidgetState.disabled)) {
                return VibanaColors.primary.withAlpha(100);
              }
              return VibanaColors.primary;
            },
          ),
          foregroundColor: WidgetStateProperty.all<Color>(Colors.white),
          padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
            const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
          textStyle: WidgetStateProperty.all<TextStyle>(
            GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          shape: WidgetStateProperty.all<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          elevation: WidgetStateProperty.resolveWith<double?>(
                (Set<WidgetState> states) {
              if (states.contains(WidgetState.pressed)) return 0;
              if (states.contains(WidgetState.disabled)) return 0;
              return 2;
            },
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VibanaColors.surfaceLight.withAlpha(204),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: VibanaColors.primaryLight.withAlpha(128)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VibanaColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VibanaColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VibanaColors.error, width: 2),
        ),
        hintStyle: GoogleFonts.lato(color: VibanaColors.textLight.withAlpha(153)),
        prefixIconColor: VibanaColors.primary,
      ),
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        elevation: 1.0,
        margin: const EdgeInsets.all(4.0),
        color: VibanaColors.surfaceLight,
        shadowColor: Colors.grey.withOpacity(0.2),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
          side: BorderSide(color: Colors.grey.shade200, width: 0.5),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: VibanaColors.primaryLight,
      scaffoldBackgroundColor: VibanaColors.scaffoldBackgroundDark,
      colorScheme: const ColorScheme.dark(
        primary: VibanaColors.primaryLight,
        secondary: VibanaColors.secondary,
        surface: VibanaColors.surfaceDark,
        error: VibanaColors.error,
        onPrimary: Colors.black,
        onSecondary: Colors.black,
        onSurface: VibanaColors.onSurfaceDark,
        onError: Colors.black,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: VibanaColors.surfaceDark,
        iconTheme: const IconThemeData(color: VibanaColors.primaryLight),
        titleTextStyle: GoogleFonts.poppins(
          color: VibanaColors.primaryLight,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      textTheme: _darkTextTheme,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color?>(
                (Set<WidgetState> states) {
              if (states.contains(WidgetState.disabled)) {
                return VibanaColors.primaryLight.withAlpha(100);
              }
              return VibanaColors.primaryLight;
            },
          ),
          foregroundColor: WidgetStateProperty.all<Color>(VibanaColors.primaryDark),
          padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
            const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
          textStyle: WidgetStateProperty.all<TextStyle>(
            GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          shape: WidgetStateProperty.all<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          elevation: WidgetStateProperty.resolveWith<double?>(
                (Set<WidgetState> states) {
              if (states.contains(WidgetState.pressed)) return 0;
              if (states.contains(WidgetState.disabled)) return 0;
              return 2;
            },
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VibanaColors.surfaceDark.withAlpha(204),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: VibanaColors.primaryDark.withAlpha(128)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VibanaColors.primaryLight, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VibanaColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: VibanaColors.error, width: 2),
        ),
        hintStyle: GoogleFonts.lato(color: VibanaColors.textDark.withAlpha(153)),
        prefixIconColor: VibanaColors.primaryLight,
      ),
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        elevation: 0.0,
        margin: const EdgeInsets.all(4.0),
        color: VibanaColors.surfaceDark,
        shadowColor: Colors.black.withOpacity(0.2),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
          side: BorderSide(color: Colors.grey.shade800, width: 0.5),
        ),
      ),
    );
  }

  static TextTheme get _lightTextTheme => TextTheme(
    displayLarge: GoogleFonts.poppins(fontSize: 57, fontWeight: FontWeight.bold, color: VibanaColors.textLight),
    displayMedium: GoogleFonts.poppins(fontSize: 45, fontWeight: FontWeight.bold, color: VibanaColors.textLight),
    displaySmall: GoogleFonts.poppins(fontSize: 36, fontWeight: FontWeight.bold, color: VibanaColors.textLight),
    headlineLarge: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w600, color: VibanaColors.textLight),
    headlineMedium: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w600, color: VibanaColors.textLight),
    headlineSmall: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w600, color: VibanaColors.textLight),
    titleLarge: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w500, color: VibanaColors.textLight),
    titleMedium: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.15, color: VibanaColors.textLight),
    titleSmall: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1, color: VibanaColors.textLight),
    bodyLarge: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.normal, color: VibanaColors.textLight),
    bodyMedium: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.normal, color: VibanaColors.textLight),
    bodySmall: GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.normal, color: VibanaColors.textLight),
    labelLarge: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: VibanaColors.primary),
    labelMedium: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: VibanaColors.textLight),
    labelSmall: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500, color: VibanaColors.textLight),
  );

  static TextTheme get _darkTextTheme => TextTheme(
    displayLarge: GoogleFonts.poppins(fontSize: 57, fontWeight: FontWeight.bold, color: VibanaColors.textDark),
    displayMedium: GoogleFonts.poppins(fontSize: 45, fontWeight: FontWeight.bold, color: VibanaColors.textDark),
    displaySmall: GoogleFonts.poppins(fontSize: 36, fontWeight: FontWeight.bold, color: VibanaColors.textDark),
    headlineLarge: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w600, color: VibanaColors.textDark),
    headlineMedium: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w600, color: VibanaColors.textDark),
    headlineSmall: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w600, color: VibanaColors.textDark),
    titleLarge: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w500, color: VibanaColors.textDark),
    titleMedium: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.15, color: VibanaColors.textDark),
    titleSmall: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1, color: VibanaColors.textDark),
    bodyLarge: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.normal, color: VibanaColors.textDark),
    bodyMedium: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.normal, color: VibanaColors.textDark),
    bodySmall: GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.normal, color: VibanaColors.textDark),
    labelLarge: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: VibanaColors.primaryLight),
    labelMedium: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: VibanaColors.textDark),
    labelSmall: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500, color: VibanaColors.textDark),
  );
}
