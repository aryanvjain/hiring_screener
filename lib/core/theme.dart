import 'package:flutter/material.dart';

/// Colours from UI_DESIGN_SPEC.md, plus the few the design needs but never named
/// (amber, red, greys). Use these instead of typing hex codes in a screen.
class AppColors {
  AppColors._();

  static const slate = Color(0xFF0F172A); // main text, dark headers
  static const indigo = Color(0xFF4F46E5); // primary buttons, links, highlights
  static const emerald = Color(0xFF10B981); // success, graded, scores
  static const surface = Color(0xFFF8FAFC); // screen background

  // Not in the spec, added so every screen uses the same ones.
  static const amber = Color(0xFFF59E0B); // in progress, under review
  static const red = Color(0xFFEF4444); // errors, time expired, close role
  static const grey = Color(0xFF64748B); // secondary text, captions
  static const border = Color(0xFFE2E8F0); // card and input outlines
  static const white = Color(0xFFFFFFFF);
}

/// Spacing from the spec: 16 screen padding, gaps of 8 / 12 / 16.
class AppSpacing {
  AppSpacing._();

  static const double screen = 16;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double radius = 12;
  static const double buttonHeight = 48;
  static const double inputHeight = 44;
}

class AppTheme {
  AppTheme._();

  // The spec uses Inter. It is not bundled yet, so Flutter falls back to the
  // default font until Inter is added under `fonts:` in pubspec.yaml.
  static const _font = 'Inter';

  /// Monospace style for scores and code, e.g. `Text('92', style: AppTheme.mono)`.
  static const mono = TextStyle(
    fontFamily: 'JetBrains Mono',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.slate,
  );

  static final light = _build();

  static ThemeData _build() {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.indigo).copyWith(
      primary: AppColors.indigo,
      onPrimary: AppColors.white,
      secondary: AppColors.emerald,
      onSecondary: AppColors.white,
      error: AppColors.red,
      surface: AppColors.surface,
      onSurface: AppColors.slate,
      outline: AppColors.border,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.border),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: _font,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.surface,
      textTheme: const TextTheme(
        // H1: 24 Bold
        headlineMedium: TextStyle(
            fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.slate),
        // H2: 18 SemiBold
        titleMedium: TextStyle(
            fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.slate),
        // Body: 14 Regular
        bodyLarge: TextStyle(fontSize: 14, color: AppColors.slate),
        bodyMedium: TextStyle(fontSize: 14, color: AppColors.slate),
        // Caption: 12 Medium
        bodySmall: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.grey),
        labelSmall: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.grey),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.slate,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.indigo,
          foregroundColor: AppColors.white,
          minimumSize: const Size(88, AppSpacing.buttonHeight),
          elevation: 0,
          textStyle:
              const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radius)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.slate,
          minimumSize: const Size(88, AppSpacing.buttonHeight),
          side: const BorderSide(color: AppColors.border),
          textStyle:
              const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radius)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.indigo),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: AppColors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        hintStyle: const TextStyle(fontSize: 14, color: AppColors.grey),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.indigo, width: 1.5),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.red),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.red, width: 1.5),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, space: 1),
    );
  }
}
