import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const ink = Color(0xFF16191D);
  static const inkSoft = Color(0xFF3D434A);
  static const muted = Color(0xFF5A6169);
  static const line = Color(0xFFE2E4E0);
  static const inputBorder = Color(0xFFCDD1CB);
  static const ground = Color(0xFFF4F5F2);
  static const surface = Color(0xFFFFFFFF);
  static const accent = Color(0xFF0E6B5C);
  static const accentSoft = Color(0xFFE3F1EE);
  static const danger = Color(0xFFA8381A);
  static const dangerSoft = Color(0xFFF6E3DD);
  static const info = Color(0xFF2B55C7);
  static const infoSoft = Color(0xFFE4EAF8);
  static const warm = Color(0xFF8A5A12);
  static const warmSoft = Color(0xFFF1ECE2);
}

const double appRadius = 10;

ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.accent,
    primary: AppColors.accent,
    onPrimary: AppColors.surface,
    primaryContainer: AppColors.accentSoft,
    onPrimaryContainer: AppColors.accent,
    error: AppColors.danger,
    errorContainer: AppColors.dangerSoft,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.muted,
    outline: AppColors.inputBorder,
    outlineVariant: AppColors.line,
  );
  final rounded = BorderRadius.circular(appRadius);

  return ThemeData(
    colorScheme: colorScheme,
    fontFamily: 'Manrope',
    scaffoldBackgroundColor: AppColors.ground,
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: rounded,
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: rounded),
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(borderRadius: rounded),
      enabledBorder: OutlineInputBorder(
        borderRadius: rounded,
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: rounded,
        borderSide: const BorderSide(color: AppColors.accent, width: 2),
      ),
    ),
  );
}
