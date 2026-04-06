import 'package:flutter/material.dart';

class AppColors {
  static const Color primary       = Color(0xFF22C55E); 
  static const Color secondary     = Color(0xFF3B82F6); 
  static const Color danger        = Color(0xFFEF4444); 
  static const Color warning       = Color(0xFFF59E0B); 
  static const Color orange        = Color(0xFFF97316);

  static const Color background    = Color(0xFF0D0D0F);
  static const Color surface       = Color(0xFF161618);
  static const Color surfaceElevated = Color(0xFF1E1E22);
  static const Color border        = Color(0xFF242428);
  static const Color textPrimary   = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8A8A9A);

  static Color ofBackground(BuildContext context) => Theme.of(context).colorScheme.background;
  static Color ofSurface(BuildContext context) => Theme.of(context).colorScheme.surface;
  static Color ofSurfaceElevated(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? surfaceElevated : const Color(0xFFF1F5F9);
  }
  static Color ofBorder(BuildContext context) => Theme.of(context).colorScheme.outline;
  static Color ofTextPrimary(BuildContext context) => Theme.of(context).colorScheme.onSurface;
  static Color ofTextSecondary(BuildContext context) => Theme.of(context).colorScheme.onSurfaceVariant;

  static Color ofPrimary(BuildContext context) => Theme.of(context).colorScheme.primary;
  static Color ofSecondary(BuildContext context) => Theme.of(context).colorScheme.secondary;
  static Color ofDanger(BuildContext context) => Theme.of(context).colorScheme.error;
  static Color ofWarning(BuildContext context) => warning; 
  static Color ofOrange(BuildContext context) => orange;
}

class AppGradients {
  static LinearGradient ofBalanceCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LinearGradient(
      colors: isDark 
          ? [const Color(0xFF1A2E1A), const Color(0xFF0D2010)] 
          : [const Color(0xFF15803D), const Color(0xFF166534)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static const LinearGradient accent = LinearGradient(
    colors: [Color(0xFF16A34A), Color(0xFF059669)],
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
  );

  static LinearGradient ofPillNavBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LinearGradient(
      colors: isDark 
          ? [const Color(0xFF1A1A1E), const Color(0xFF161618)] 
          : [Colors.white, const Color(0xFFF8FAFC)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
  }
}

class AppTheme {
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: 'Archivo',
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      background: AppColors.background,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.border,
      error: AppColors.danger,
    ),
  );

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFFAFAFA),
    fontFamily: 'Archivo',
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      background: Color(0xFFFAFAFA),
      surface: Colors.white,
      onSurface: Color(0xFF0F172A),
      onSurfaceVariant: Color(0xFF64748B),
      outline: Color(0xFFE2E8F0),
    ),
  );
}