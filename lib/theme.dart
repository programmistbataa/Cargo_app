import 'package:flutter/material.dart';

abstract final class CargoColors {
  static const background = Color(0xFF0B0C0E);
  static const surface = Color(0xFF15171A);
  static const surfaceRaised = Color(0xFF1E2024);
  static const border = Color(0xFF303338);
  static const yellow = Color(0xFFFFC928);
  static const yellowSoft = Color(0xFFFFD95B);
  static const text = Color(0xFFF5F5F2);
  static const muted = Color(0xFF9B9DA3);
  static const green = Color(0xFF62D29A);
  static const red = Color(0xFFFF6868);
}

abstract final class CargoTheme {
  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: CargoColors.yellow,
      onPrimary: CargoColors.background,
      secondary: CargoColors.yellowSoft,
      onSecondary: CargoColors.background,
      surface: CargoColors.surface,
      onSurface: CargoColors.text,
      error: CargoColors.red,
      onError: CargoColors.background,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: CargoColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: CargoColors.background,
        foregroundColor: CargoColors.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CargoColors.surfaceRaised,
        hintStyle: const TextStyle(color: CargoColors.muted),
        labelStyle: const TextStyle(color: CargoColors.muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CargoColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CargoColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CargoColors.yellow, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CargoColors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CargoColors.red, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: CargoColors.yellow,
          foregroundColor: CargoColors.background,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CargoColors.text,
          side: const BorderSide(color: CargoColors.border),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: CargoColors.yellow),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: CargoColors.yellow,
        foregroundColor: CargoColors.background,
      ),
      dividerTheme: const DividerThemeData(color: CargoColors.border),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CargoColors.surfaceRaised,
        contentTextStyle: const TextStyle(color: CargoColors.text),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
